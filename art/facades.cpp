// Bake the architectural pigment from the Blender meshes in facades.py.
// The rays are normal to the actual wall or roof plane, in centimetres.
// A little short-range ambient occlusion preserves eaves and sills.
// Alpha stores the fraction of glass, to light windows after sunset.
#include <embree4/rtcore.h>
#include <zstd.h>
#include <vector>
#include <cmath>
#include <fstream>
#include <iostream>
#include <algorithm>
#include <stdexcept>
#include <cstdint>
using std::vector;
struct Vec{
    float x,y,z;
    Vec operator+(Vec q)const{return {x+q.x,y+q.y,z+q.z};}
    Vec operator-(Vec q)const{return {x-q.x,y-q.y,z-q.z};}
    Vec operator*(float d)const{return {x*d,y*d,z*d};}
    float dot(Vec b)const{return x*b.x+y*b.y+z*b.z;}
    Vec unit()const{return *this*(1.f/std::sqrt(std::max(.0001f,dot(*this))));}
    Vec cross(Vec b)const{return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
};
struct Sample{Vec p,color;float glass;};
struct Triangle{unsigned a,b,c;};
struct Plane{int x,y,w,h;Vec p,u,v; float near,back;};
template<class T> void read(std::ifstream& f,T *data,size_t count=1){
    f.read(reinterpret_cast<char*>(data),sizeof(T)*count);
    if(!f) throw std::runtime_error("Unexpected end of Blender export");
}
RTCRay ray(Vec p,Vec d,float maxd){
    RTCRay r{};
    r.org_x=p.x;r.org_y=p.y;r.org_z=p.z;
    r.dir_x=d.x;r.dir_y=d.y;r.dir_z=d.z;
    r.tnear=.06f;r.tfar=maxd;r.mask=0xffffffff;
    return r;
}
float sheltered(RTCScene scene,Vec p,Vec axis,Vec h){
    const Vec d[]={{.01f,.07f,.999f},{.49f,.43f,.77f},{-.49f,.43f,.77f},
                   {-.49f,-.43f,.77f},{.49f,-.43f,.77f},
                   {.91f,.06f,.39f},{-.07f,.91f,.39f},{-.91f,-.06f,.39f},{.07f,-.91f,.39f}};
    Vec v=axis.cross(h).unit();
    h=v.cross(axis);
    p=p+axis*.26f;
    float occ=0;
    for(Vec q:d){
        Vec dir=h*q.x+v*q.y+axis*q.z;
        RTCRay r=ray(p,dir,37.f);
        rtcOccluded1(scene,&r);
        if(r.tfar<0) occ+=1.f;
    }
    return occ/9.f;
}
int main(int argc,char** argv){
    if(argc!=1 && argc!=3) throw std::runtime_error("Expected input and output paths");
    std::ifstream f(argc==1?"build/walls.bin":argv[1],std::ios::binary);
    int w,pad,count;
    read(f,&w);read(f,&pad);read(f,&count);
    int h=w/2;
    vector<uint8_t> out(w*h*4);
    auto device=rtcNewDevice("threads=2");
    while(count--){
        unsigned n,m,k;read(f,&n);read(f,&m);read(f,&k);
        vector<Sample> input(n);
        vector<Triangle> indices(m);
        vector<Plane> surfaces(k);
        read(f,input.data(),n);
        read(f,indices.data(),m);
        read(f,surfaces.data(),k);
        auto scene=rtcNewScene(device);
        auto geom=rtcNewGeometry(device,RTC_GEOMETRY_TYPE_TRIANGLE);
        rtcSetSharedGeometryBuffer(geom,RTC_BUFFER_TYPE_VERTEX,0,RTC_FORMAT_FLOAT3,input.data(),0,sizeof(Sample),n);
        rtcSetSharedGeometryBuffer(geom,RTC_BUFFER_TYPE_INDEX,0,RTC_FORMAT_UINT3,indices.data(),0,sizeof(Triangle),m);
        rtcCommitGeometry(geom);rtcAttachGeometry(scene,geom);
        rtcReleaseGeometry(geom);rtcCommitScene(scene);
        for(auto s:surfaces){
            if(s.y+s.h+pad>h || s.x+s.w+pad>w || s.x<pad || s.y<pad)
                throw std::runtime_error("Wall outside atlas");
            auto normal=s.u.cross(s.v).unit();
            auto right=s.u.unit();
            #pragma omp parallel for schedule(dynamic,4)
            for(int i=-pad;i<s.h+pad;i++) for(int j=-pad;j<s.w+pad;j++){
                Vec color{};float glass=0;
                for(int a=0;a<4;a++){
                    float x=(std::clamp(j,0,s.w-1)+.25f+.5f*(a%2))/s.w;
                    float y=1-(std::clamp(i,0,s.h-1)+.25f+.5f*(a/2))/s.h;
                    auto p=s.p+s.u*x+s.v*y+normal*s.near;
                    RTCRayHit probe{};
                    probe.ray=ray(p,normal*-1.f,s.near+s.back);
                    probe.hit.geomID=RTC_INVALID_GEOMETRY_ID;
                    rtcIntersect1(scene,&probe);
                    if(probe.hit.geomID==RTC_INVALID_GEOMETRY_ID){
                        color=color+(normal.z>.42f?Vec{.61f,.25f,.14f}:Vec{.54f,.305f,.19f});
                        continue;
                    }
                    auto tri=indices[probe.hit.primID];
                    auto u=probe.hit.u;
                    auto v=probe.hit.v;
                    auto& a0=input[tri.a];auto& b0=input[tri.b];auto& c0=input[tri.c];
                    auto front=(b0.p-a0.p).cross(c0.p-a0.p).unit();
                    if(front.dot(normal)<0) front=front*-1.f;
                    Vec tint=a0.color*(1-u-v)+b0.color*u+c0.color*v;
                    float mask=a0.glass*(1-u-v)+b0.glass*u+c0.glass*v;
                    Vec q=p-normal*probe.ray.tfar;
                    float occlusion=sheltered(scene,q,front,right);
                    float relief=(front.z-normal.z)*.113f;
                    float lift=std::clamp((s.near-probe.ray.tfar)*.0037f,-.146f,.056f);
                    color=color+tint*(.992f+relief+lift-.359f*occlusion);
                    glass+=mask;
                }
                auto b=&out[((s.y+i)*w+(s.x+j))*4];
                auto write=[](float q)->uint8_t{return std::clamp(std::lround(q*63.75f),0L,255L);};
                b[0]=write(color.x);b[1]=write(color.y);b[2]=write(color.z);b[3]=write(glass);
            }
        }
        rtcReleaseScene(scene);
    }
    rtcReleaseDevice(device);
    vector<char> z(ZSTD_compressBound(out.size()));
    auto size=ZSTD_compress(z.data(),z.size(),out.data(),out.size(),17);
    if(ZSTD_isError(size))throw std::runtime_error("Atlas compression");
    std::ofstream binary(argc==1?"game/assets/town/facades.field":argv[2],std::ios::binary);
    binary.write(z.data(),size);
    if(!binary)throw std::runtime_error("Failed to write wall pigment");
    std::cout<<"Facade pigment. "<<w<<" x "<<h<<" -> "<<size<<" bytes\n";
}

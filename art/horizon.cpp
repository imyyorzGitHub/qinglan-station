// Offline lighting prepass. Read the placed Godot triangles and integrate
// skylight visibility in a volume and at the soil surface. Run only when
// changing static scenery. Requires Embree 4, any C++17 compiler and -fopenmp.
#include <embree4/rtcore.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <vector>
namespace {
struct Point { float x,y,z; };
constexpr int N=256, NY=64, G=1536;
constexpr float W=72, H=16;
constexpr unsigned Town=1, Land=2, Far=4;
constexpr int Rays=64;
constexpr int SoilRays=96;
using Bytes=std::vector<uint8_t>;

void add_mesh(RTCDevice device,RTCScene scene,const char *where,unsigned mask){
    std::ifstream f(where,std::ios::binary|std::ios::ate);
    size_t size=static_cast<size_t>(f.tellg());
    if (!f || size%36 || !size) throw std::runtime_error(where);
    f.seekg(0);
    RTCGeometry g=rtcNewGeometry(device,RTC_GEOMETRY_TYPE_TRIANGLE);
    auto v=rtcSetNewGeometryBuffer(g,RTC_BUFFER_TYPE_VERTEX,0,RTC_FORMAT_FLOAT3,12,size/12);
    f.read(static_cast<char*>(v),size);
    auto ix=static_cast<unsigned*>(rtcSetNewGeometryBuffer(g,RTC_BUFFER_TYPE_INDEX,0,RTC_FORMAT_UINT3,12,size/36));
    for(unsigned i=0;i<size/12;i++) ix[i]=i;
    rtcSetGeometryMask(g,mask);
    rtcCommitGeometry(g);
    rtcAttachGeometry(scene,g);
    rtcReleaseGeometry(g);
}

inline float hit(RTCScene scene,Point p,Point d,unsigned mask,float maxdist){
    RTCRayHit rh{};
    rh.ray.org_x=p.x;rh.ray.org_y=p.y;rh.ray.org_z=p.z;
    rh.ray.dir_x=d.x;rh.ray.dir_y=d.y;rh.ray.dir_z=d.z;
    rh.ray.mask=mask;
    rh.ray.tnear=.0015f;
    rh.ray.tfar=maxdist;
    rh.hit.geomID=RTC_INVALID_GEOMETRY_ID;
    rtcIntersect1(scene,&rh);
    return rh.hit.geomID==RTC_INVALID_GEOMETRY_ID ? 1.e6f:rh.ray.tfar;
}

template<int Count> std::array<Point,Count> bundle(bool ground){
    std::array<Point,Count> rays;
    for(int j=0;j<Count;j++){
        float t=(j+.5f)/Count;
        // Cosine weighted above the path, softer, nearly spherical
        // sky transfer at the eaves. Preserve some warm floor bounce.
        float h=ground ? std::sqrt(t) : (std::pow(t,.693f)*1.69f-.69f);
        float r=std::sqrt(1.f-h*h);
        float a=j*2.39996323f;
        rays[j]={r*std::cos(a),h,r*std::sin(a)};
    }
    return rays;
}
template<size_t Count>
float openness(RTCScene scene,Point p,const std::array<Point,Count> &rays,bool ground){
    float blocked=0;
    unsigned mask=ground ? Town : Town|Land;
    for(auto d:rays) {
        float r=hit(scene,p,d,mask,4.86f);
        if(r<4.86f) {
            float wide=.422f/(1.f+.303f*r*r);
            float tight=.578f/(1.f+5.24f*r*r);
            blocked+=wide+tight;
        }
    }
    return std::min(1.f,blocked/Count);
}
inline uint8_t byte(float x) {return static_cast<uint8_t>(std::clamp(255.f*x+.5f,0.f,255.f));}
inline int pixel(int x,int y,int z) {return (y>>3)*(8*N*N)+(y&7)*N+z*(8*N)+x;}
inline int loc(int x,int y,int z) {return (y*N+z)*N+x;}
inline float coord(int n, int side) {return ((n+.5f)/side-.5f)*W;}
inline float height(RTCScene s,float x,float z) {return 30.f-hit(s,{x,30.f,z},{0,-1,0},Land,110.f);}
void volume(RTCScene scene,Bytes &field){
    auto rays=bundle<Rays>(false);
    Bytes raw(N*N*NY);
    #pragma omp parallel for schedule(dynamic,2)
    for(int z=0;z<N;z++){
        for(int x=0;x<N;x++){
            float px=coord(x,N),pz=coord(z,N);
            float floor=height(scene,px,pz);
            if(floor<-.74f) continue;
            for(int y=0;y<NY;y++){
                float h=(y+.5f)*H/NY-.5f;
                if(h<floor-.43f || h>floor+13.2f) continue;
                Point p{px,h,pz};
                raw[loc(x,y,z)]=byte(openness(scene,p,rays,false));
            }
        }
        if(z%32==0) std::cout<<"Ambient "<<z<<"/"<<N<<std::endl;
    }
    // Dampen the coarsest noise, without blurring corners or narrow porches.
    for(int y=1;y<NY-1;y++)for(int z=1;z<N-1;z++)for(int x=1;x<N-1;x++){
        int p=loc(x,y,z);
        float v=.698f*raw[p]+.050333f*(raw[p-1]+raw[p+1]+raw[p-N]+raw[p+N]+raw[p-N*N]+raw[p+N*N]);
        field[pixel(x,y,z)]=uint8_t(v+.5f);
    }
}
void soil(RTCScene scene,Bytes &field){
    auto rays=bundle<SoilRays>(true);
    Bytes raw(G*G);
    #pragma omp parallel for schedule(dynamic,8)
    for(int z=0;z<G;z++){
        for(int x=0;x<G;x++){
            float px=coord(x,G),pz=coord(z,G);
            float floor=height(scene,px,pz);
            if(floor<-.21f) continue;
            Point p{px,floor+.014f,pz};
            float o=openness(scene,p,rays,true);
            raw[z*G+x]=byte(o);
        }
        if(z%192==0) std::cout<<"Soil "<<z<<"/"<<G<<std::endl;
    }
    int start=N*N*NY;
    for(int z=1;z<G-1;z++)for(int x=1;x<G-1;x++){
        int p=z*G+x;
        field[start+p]=(8*raw[p]+2*(raw[p-1]+raw[p+1]+raw[p-G]+raw[p+G])+raw[p-G-1]+raw[p-G+1]+raw[p+G-1]+raw[p+G+1]+10)/20;
    }
}
// Characters can be on a path, standing on a bridge, sitting in the
// streetcar or airborne. Gather a soft visibility cone at half-metre
// intervals up to 19 m for three sun angles. The volume is stored as a
// small atlas for the GL compatibility renderer and WebGL 2.
bool sunlight(RTCScene scene){
    constexpr int R=192,L=40,D=8,Samples=9;
    constexpr Point suns[3]={{-.577f,1.f,.608f},{-.227f,1.f,.58f},{-2.659f,1.f,1.822f}};
    Bytes result(3*R*R*L,0);
    #pragma omp parallel for schedule(dynamic,4)
    for(int z=0;z<R;z++)for(int x=0;x<R;x++){
        float px=(x+.5f-R*.5f)*.5f, pz=(z+.5f-R*.5f)*.5f;
        float bottom=std::max(-.2f,height(scene,px,pz));
        for(int layer=0;layer<L;layer++){
            Point p{px,(layer+.5f)*.5f-.5f,pz};
            if(p.y<bottom-.15f || p.y>bottom+13.f) continue;
            int i=(layer/D)*D*R*R+(layer%D)*R+z*R*D+x;
            for(int j=0;j<3;j++){
                float shadow=0;
                for(int k=0;k<Samples;k++){
                    float a=k*2.39996323f;
                    float r=(j==2?.236f:.136f)*std::sqrt((k+.13f)/Samples);
                    Point dir{suns[j].x+r*std::cos(a),1.f,suns[j].z+r*std::sin(a)};
                    float length=hit(scene,p,dir,Town|Land,14.f);
                    if(length<14.f) shadow+=(1.f/(1.f+.0037f*length*length));
                }
                result[3*i+j]=byte(shadow/Samples);
            }
        }
    }
    std::ofstream f("build/sunlight.raw",std::ios::binary);
    f.write(reinterpret_cast<const char*>(result.data()),result.size());
    std::cout<<"Sunlight "<<result.size()<<" bytes"<<std::endl;
    return bool(f);
}
// One survey shared by the high and low quality sea. Channels encode the
// distance to a wet edge, top elevation, broad daylight and dusk shadows.
// Bridge spans must cast shadows without turning into islands, so we
// examine the waterline separately from the overhead view.
bool tide(RTCScene scene) {
    constexpr int M=1536;
    constexpr float world=192.f;
    constexpr float offset=.06f;
    constexpr int limit=800;
    constexpr unsigned all=Town|Land|Far;
    Bytes data(4*M*M);
    std::vector<int> shore(M*M,limit);
    #pragma omp parallel for schedule(dynamic,2)
    for(int z=0; z<M; z++) for(int x=0; x<M; x++) {
        int i=z*M+x;
        float px=coord(x,M)*world/W, pz=coord(z,M)*world/W;
        Point q{px,offset,pz};
        float high=38.f-hit(scene,{px,38.f,pz},{0,-1,0},all,44.f);
        data[4*i+1]=byte(high/23.f);
        float land=38.f-hit(scene,{px,38.f,pz},{0,-1,0},Far|Land,41.f);
        float gap=hit(scene,q,{0,1,0},Town,8.f);
        if(land>offset-.021f || gap<.47f) {
            shore[i]=0;
            continue;
        }
        if(high>offset && gap<7.88f){
            if(hit(scene,q,{0,-1,0},Town,.33f)<.32f) shore[i]=0;
        }
        if(std::max(std::abs(px),std::abs(pz))>58.f) continue;
        for(int j=0; j<2; j++) {
            float shade=0;
            for(int k=0;k<5;k++) {
                float a=k*2.39996323f;
                float l=j ? 2.70144f : .459f;
                float h=j ? 1.83666f : .603f;
                Point dir{-l+std::cos(a)*.043f,1.f,h+std::sin(a)*.04f};
                float d=hit(scene,q,dir,Town|Land,12.f);
                if(d<12.f) shade+=.2f/(1.f+.026f*d*d);
            }
            if(gap<7.88f) shade=std::max(shade,.879f/(1.f+.148f*gap*gap));
            data[4*i+2+j]=byte(shade);
        }
    }
    // Unsigned chamfer distance for broken bands of foam.
    for(int d:{1,-1}) {
        for(int z=d==1?1:M-2;z>0 && z<M-1;z+=d) {
            for(int x=d==1?1:M-2;x>0 && x<M-1;x+=d){
                int p=z*M+x;
                shore[p]=std::min({shore[p],shore[p-d]+10,shore[p-M*d]+10,
                                   shore[p-M*d-d]+14,shore[p-M*d+d]+14});
            }
        }
    }
    for(int i=0;i<M*M;i++) data[4*i]=byte(float(shore[i])/limit);
    std::ofstream f("build/tide.raw",std::ios::binary);
    f.write(reinterpret_cast<const char*>(data.data()),data.size());
    return bool(f);
}
}
int main(int argc,char **argv){
    RTCDevice device=rtcNewDevice(nullptr);
    RTCScene scene=rtcNewScene(device);
    add_mesh(device,scene,"build/town.tri",Town);
    add_mesh(device,scene,"build/floor.tri",Land);
    add_mesh(device,scene,"build/offshore.tri",Far);
    rtcCommitScene(scene);
    if(rtcGetDeviceError(device)!=RTC_ERROR_NONE) return 1;
    if(!sunlight(scene)) return 1;
    if(argc>1 && std::string(argv[1])=="sunlight"){
        rtcReleaseScene(scene);
        rtcReleaseDevice(device);
        return 0;
    }
    if(!tide(scene)) return 1;
    if(argc>1 && std::string(argv[1])=="coast") {
        rtcReleaseScene(scene);
        rtcReleaseDevice(device);
        return 0;
    }
    Bytes data(N*N*NY+G*G);
    soil(scene,data);
    volume(scene,data);
    std::ofstream field("build/horizon.raw",std::ios::binary);
    field.write(reinterpret_cast<const char*>(data.data()),data.size());
    rtcReleaseScene(scene);
    rtcReleaseDevice(device);
    if(!field) return 1;
    return 0;
}

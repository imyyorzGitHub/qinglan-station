// Indoors the player can take a photograph from almost any angle.
// Store a spatial field and interpolate it in the direction of a surface
// normal. Channels are diffuse occlusion, indirect window light and
// visibility towards two finite sun disks. Do not bake material colours.
#include <embree4/rtcore.h>
#include <zstd.h>
#include <vector>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <stdexcept>
using std::vector;
using Byte=std::uint8_t;
struct Vec{
    float x,y,z;
    Vec operator+(Vec a)const{return {x+a.x,y+a.y,z+a.z};}
    Vec operator*(float k)const{return {x*k,y*k,z*k};}
    float sq()const{return x*x+y*y+z*z;}
    Vec unit()const{return *this*(1.f/std::sqrt(std::max(.00001f,sq())));}
};
struct Tri{unsigned a,b,c;};
RTCRay ray(Vec p,Vec v,float end){
    RTCRay r{};
    r.org_x=p.x;r.org_y=p.y;r.org_z=p.z;
    r.dir_x=v.x;r.dir_y=v.y;r.dir_z=v.z;
    r.tnear=.001f;r.tfar=end;r.mask=0xffffffff;
    return r;
}
bool visible(RTCScene scene,Vec p,Vec v){
    RTCRay r=ray(p,v,12.f);
    rtcOccluded1(scene,&r);
    return r.tfar>0;
}
float distance(RTCScene scene,Vec p,Vec v){
    RTCRayHit rh{};
    rh.ray=ray(p,v,.985f);
    rh.hit.geomID=RTC_INVALID_GEOMETRY_ID;
    rtcIntersect1(scene,&rh);
    return rh.ray.tfar;
}
Byte light(RTCScene scene,Vec p,Vec direction,const vector<Vec>& disk){
    int lit=0;
    for(Vec v:disk)lit+=visible(scene,p,direction+v);
    return Byte((lit*255+disk.size()/2)/disk.size());
}
int main(){
    std::ifstream in("build/parlour.bin",std::ios::binary);
    unsigned n=0,m=0;
    in.read((char*)&n,sizeof(n));in.read((char*)&m,sizeof(m));
    if(!in||!n||!m)throw std::runtime_error("Missing geometry for the waiting room");
    // Extra 4 bytes for the final vectorised vertex load.
    vector<Vec> points(n+1);vector<Tri> indices(m);
    in.read((char*)points.data(),sizeof(Vec)*n);
    in.read((char*)indices.data(),sizeof(Tri)*m);
    if(!in)throw std::runtime_error("Incomplete Blender export");
    auto dev=rtcNewDevice("threads=2");
    auto scene=rtcNewScene(dev);
    auto mesh=rtcNewGeometry(dev,RTC_GEOMETRY_TYPE_TRIANGLE);
    rtcSetSharedGeometryBuffer(mesh,RTC_BUFFER_TYPE_VERTEX,0,RTC_FORMAT_FLOAT3,points.data(),0,sizeof(Vec),n);
    rtcSetSharedGeometryBuffer(mesh,RTC_BUFFER_TYPE_INDEX,0,RTC_FORMAT_UINT3,indices.data(),0,sizeof(Tri),m);
    rtcCommitGeometry(mesh);rtcAttachGeometry(scene,mesh);
    rtcReleaseGeometry(mesh);rtcCommitScene(scene);
    vector<Vec> ball,disk,sky;
    for(int j=0;j<72;j++){
        float h=1.f-(j+.5f)*2.f/72.f;
        float a=2.39996323f*j,r=std::sqrt(1.f-h*h);
        ball.push_back({r*std::cos(a),h,r*std::sin(a)});
    }
    for(int j=0;j<19;j++){
        float r=std::sqrt(j/18.f),a=j*2.39996323f;
        float u=r*std::cos(a),v=r*std::sin(a);
        disk.push_back({.0162f*u,.0162f*v,0.f});
        sky.push_back(Vec{.97f*u,v*.76f+.27f,-1.f}.unit());
    }
    vector<Byte> field(1600*896*4);
    #pragma omp parallel for schedule(dynamic,2)
    for(int k=0;k<80;k++){
        for(int z=0;z<112;z++)for(int x=0;x<160;x++){
            Vec p{(x+.5f)/16.f-5.f,(k+.5f)/16.f,(z+.5f)/16.f-3.5f};
            Byte *out=&field[4*(1600*(112*(k/10)+z)+160*(k%10)+x)];
            if(std::abs(p.x)>4.71f || p.y>4.18f || p.z<-3.37f)continue;
            float cover=0;
            for(Vec v:ball){
                float d=1.f-distance(scene,p,v)/.985f;
                cover+=d*(.62f+.38f*d);
            }
            out[0]=Byte(255.f*(1.f-cover/ball.size())+.5f);
            if(p.z< -3.28f || p.y>3.91f || std::abs(p.x)>4.61f)continue;
            int hit=0;
            for(Vec v:sky)hit+=visible(scene,p,v);
            out[1]=Byte((hit*255+sky.size()/2)/sky.size());
            float reach=p.z+3.19f;
            if(p.y+reach*.481f<3.57f)
                out[2]=light(scene,p,{.394f,.508f,-1.f},disk);
            if(p.y+reach*.253f<3.57f)
                out[3]=light(scene,p,{-.301f,.28f,-1.f},disk);
        }
    }
    vector<Byte> dest(ZSTD_compressBound(field.size()));
    auto written=ZSTD_compress(dest.data(),dest.size(),field.data(),field.size(),17);
    if(ZSTD_isError(written))throw std::runtime_error(ZSTD_getErrorName(written));
    std::ofstream out("game/assets/nature/lamplight.field",std::ios::binary);
    out.write((const char*)dest.data(),written);
    if(!out)throw std::runtime_error("Cannot store the room lighting");
    std::cout<<"Three windows, "<<m<<" triangles, "<<written<<" compressed bytes"<<std::endl;
    rtcReleaseScene(scene);rtcReleaseDevice(dev);
}

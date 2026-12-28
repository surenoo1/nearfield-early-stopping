/* Run time of the first scoring and of one re-ranking step (single thread).
   gcc -O3 -ffast-math -march=native -o timing timing.c -lm */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
#include <string.h>
#define M 5983
#define L 16
#define Q 3000
#define NB 32
#define NA 1783   /* angle differences on the grid */
#define NK 33     /* curvature differences on the grid */
static float T[M][L], sc[M], lp[M], tab[NK][NA], tmp[M]; static int ia[M], ks[M], idx[M], pos[Q];
static double now(void){struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return t.tv_sec*1e6+t.tv_nsec*1e-3;}
static int cmpd(const void*a,const void*b){double x=*(double*)a,y=*(double*)b; return (x>y)-(x<y);}
static float kth(float*a,int n,int k){int l=0,r=n-1; while(l<r){float p=a[(l+r)/2];int i=l,j=r; while(i<=j){while(a[i]>p)i++;while(a[j]<p)j--; if(i<=j){float t=a[i];a[i]=a[j];a[j]=t;i++;j--;}} if(k<=j)r=j; else if(k>=i)l=i; else break;} return a[k];}
int main(void){ static double t1[2000],t2[2000]; float s=0;
 for(int i=0;i<M;i++){for(int l=0;l<L;l++)T[i][l]=-30.f*rand()/RAND_MAX; lp[i]=-5; ia[i]=rand()%890; ks[i]=rand()%17;}
 for(int k=0;k<NK;k++)for(int a=0;a<NA;a++)tab[k][a]=-25.f*rand()/RAND_MAX;
 for(int it=0;it<2000;it++){ float R[L]; int rep[L]={0}; for(int l=0;l<L;l++)R[l]=-60-10.f*rand()/RAND_MAX; for(int l=0;l<4;l++)rep[l*3]=1; float r4=-70;
  double a=now();
  for(int i=0;i<M;i++){float m=0,x=0; for(int l=0;l<L;l++)m+=rep[l]*(R[l]-T[i][l]); m*=.25f; for(int l=0;l<L;l++){float d=R[l]-T[i][l]-m,c=T[i][l]+m-r4; c=c>0?c:0; x+=rep[l]?d*d:c*c;} sc[i]=lp[i]-x*.02f;}
  memcpy(tmp,sc,sizeof sc); float th=kth(tmp,M,NB-1); int nb=0,b[M]; for(int i=0;i<M;i++) if(sc[i]>=th) b[nb++]=i;
  double c=now();
  memcpy(tmp,sc,sizeof sc); th=kth(tmp,M,Q-1); int n=0; for(int i=0;i<M;i++) if(sc[i]>=th&&n<Q) idx[n++]=i;
  for(int i=0;i<n;i++)pos[i]=-ks[idx[i]]*NA-ia[idx[i]];
  static float x[Q]; memset(x,0,sizeof x);
  for(int j=0;j<NB;j++){int aj=ia[b[j]],kj=ks[b[j]]; float rj=-60; 
   const float*g0=&tab[0][0]+(kj+16)*NA+aj+891;
   if(j<4) for(int i=0;i<n;i++){float d=rj+55-g0[pos[i]]; d*=d; x[i]+=d<64?d:64;}
   else for(int i=0;i<n;i++){float d=g0[pos[i]]-55-r4; d=d>0?d:0; d*=d; x[i]+=d<64?d:64;} }
  for(int i=0;i<n;i++)sc[idx[i]]-=x[i]*.055f;
  memcpy(tmp,sc,sizeof sc); s+=kth(tmp,M,NB-1);
  double e=now(); t1[it]=c-a; t2[it]=e-c; }
 qsort(t1,2000,8,cmpd); qsort(t2,2000,8,cmpd);
 printf("scoring median %.0f us, 99%% %.0f us; re-ranking median %.0f us, 99%% %.0f us (%g)\n",t1[1000],t1[1980],t2[1000],t2[1980],s); }

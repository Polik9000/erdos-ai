/* Erdős #1073: all composite u < X with u | n!+1 for some n (OEIS A256519).
 *
 * Facts used (u composite, u | n!+1):
 *  - every prime factor q of u satisfies q > n (q <= n would divide n!);
 *  - u/q > n for each prime factor q (u/q > 1 has only prime factors > n), hence n < X/q;
 *  - u = q*m with m >= 5, so q <= X/5.
 * So for each prime q <= X/5 we compute n! mod q^E for n < min(q, X/q) (E = largest e with
 * q^e < X, E = 1 if q^2 >= X) and record (n, q, v_q(n!+1) capped at E) whenever q | n!+1.
 * Then for every n the composite divisors of n!+1 below X are the products of the recorded
 * prime powers (total exponent >= 2) below X.  All u are collected, sorted and de-duplicated.
 * Output: file with one line per u: "u least_n all_n factorisation"; A(x) for x = 10^k on stdout.
 * Usage: factorial_divisors X outfile   (X <= 2e11)        compile: cc -O2 -fopenmp
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <omp.h>
typedef unsigned __int128 u128;
typedef struct { uint64_t q; uint32_t n; uint32_t v; } rec_t;
static rec_t *R; static size_t nR=0, capR=0;
static void addrec(rec_t r){
  #pragma omp critical
  { if(nR==capR){ capR=capR?2*capR:1<<20; R=realloc(R,capR*sizeof(rec_t)); } R[nR++]=r; }
}
static int cmprec(const void*a,const void*b){ const rec_t*x=a,*y=b; if(x->n!=y->n) return x->n<y->n?-1:1; return x->q<y->q?-1:(x->q>y->q); }
static uint64_t X;
typedef struct { uint64_t u; uint32_t n; uint8_t nf; uint64_t f[8]; uint8_t e[8]; } urec_t;
static urec_t *U; static size_t nU=0, capU=0;
static uint64_t fq[8]; static uint8_t fe[8]; static int nfs=0; static uint32_t curn;
static void addu(uint64_t u){ if(nU==capU){ capU=capU?2*capU:1<<16; U=realloc(U,capU*sizeof(urec_t)); }
  urec_t r; r.u=u; r.n=curn; r.nf=(uint8_t)nfs; for(int i=0;i<nfs;i++){ r.f[i]=fq[i]; r.e[i]=fe[i]; } U[nU++]=r; }
static int cmpu(const void*a,const void*b){ const urec_t*x=a,*y=b; if(x->u!=y->u) return x->u<y->u?-1:1; return x->n<y->n?-1:(x->n>y->n); }
/* DFS over prime powers of one n (primes ascending, so f[0] is the least prime factor) */
static void dfs(rec_t *a,int k,int i,uint64_t prod,int tot){
  if(tot>=2) addu(prod);
  for(int j=i;j<k;j++){ uint64_t p=prod; for(uint32_t e=1;e<=a[j].v;e++){ if((u128)p*a[j].q>=X) break; p*=a[j].q;
      fq[nfs]=a[j].q; fe[nfs]=(uint8_t)e; nfs++; dfs(a,k,j+1,p,tot+e); nfs--; } }
}
/* process one prime q */
static void doprime(uint64_t q){
  uint64_t nmax = X/q; if(nmax>q-1) nmax=q-1;
  if((u128)q*q < X){
    uint64_t M=q; int E=1; while((u128)M*q < X){ M*=q; E++; }
    uint64_t f=1;
    for(uint64_t n=1;n<=nmax;n++){ f=(uint64_t)(((u128)f*(n%M))%M);
      uint64_t g=f+1; if(g==M) g=0;
      if(g%q==0){ uint32_t v=0; uint64_t t=g; if(t==0) v=E; else { while(t%q==0 && v<(uint32_t)E){ t/=q; v++; } } rec_t r={q,(uint32_t)n,v}; addrec(r); } }
  } else if(q < (1ULL<<32)){
    uint64_t f=1;
    for(uint64_t n=1;n<=nmax;n++){ f=(f*n)%q; if(f==q-1){ rec_t r={q,(uint32_t)n,1}; addrec(r);} }
  } else {
    uint64_t f=1;
    for(uint64_t n=1;n<=nmax;n++){ f=(uint64_t)(((u128)f*n)%q); if(f==q-1){ rec_t r={q,(uint32_t)n,1}; addrec(r);} }
  }
}
int main(int argc,char**argv){
  X = strtoull(argv[1],0,10); const char*out=argv[2];
  uint64_t Q = X/5;               /* largest prime to consider */
  uint64_t B = (uint64_t)sqrtl((long double)Q)+2;
  char *c=calloc(B+1,1); uint32_t *bp=malloc(4*(B/2+10)); int nb=0;
  for(uint64_t i=2;i<=B;i++) if(!c[i]){ bp[nb++]=(uint32_t)i; for(uint64_t j=i*i;j<=B;j+=i) c[j]=1; }
  const uint64_t S=1<<24; uint8_t *seg=malloc(S); uint64_t *ps=malloc(8*S);
  for(uint64_t L=2; L<=Q; L+=S){
    uint64_t H=L+S-1; if(H>Q) H=Q; uint64_t len=H-L+1; memset(seg,0,len);
    for(int t=0;t<nb;t++){ uint64_t p=bp[t]; if(p*p>H) break; uint64_t st=((L+p-1)/p)*p; if(st<p*p) st=p*p; for(uint64_t j=st;j<=H;j+=p) seg[j-L]=1; }
    size_t np=0; for(uint64_t i=0;i<len;i++) if(!seg[i]) ps[np++]=L+i;
    #pragma omp parallel for schedule(dynamic,64)
    for(size_t i=0;i<np;i++) doprime(ps[i]);
  }
  qsort(R,nR,sizeof(rec_t),cmprec);
  fprintf(stderr,"records (n,q): %zu\n",nR);
  for(size_t i=0;i<nR;){ size_t j=i; while(j<nR && R[j].n==R[i].n) j++; curn=R[i].n; dfs(R+i,(int)(j-i),0,1,0); i=j; }
  qsort(U,nU,sizeof(urec_t),cmpu);
  /* one line per u: u, least n, all n (comma list), factorisation */
  FILE*f=fopen(out,"w"); size_t m=0;
  for(size_t i=0;i<nU;){ size_t j=i; fprintf(f,"%llu %u ",(unsigned long long)U[i].u,U[i].n);
    for(;j<nU && U[j].u==U[i].u;j++) fprintf(f,"%s%u",j>i?",":"",U[j].n);
    fprintf(f," "); for(int t=0;t<U[i].nf;t++) fprintf(f,"%s%llu^%u",t?"*":"",(unsigned long long)U[i].f[t],U[i].e[t]);
    fprintf(f,"\n"); U[m++]=U[i]; i=j; }
  fclose(f); nU=m;
  for(uint64_t x=100;x<=X;x*=10){ size_t k=0; while(k<nU && U[k].u<x) k++; printf("A(%llu) = %zu\n",(unsigned long long)x,k); }
  printf("X=%llu total %zu\n",(unsigned long long)X,nU);
  return 0;
}

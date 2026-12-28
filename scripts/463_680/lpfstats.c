/* Least-prime-factor statistics for Erdős #463 and #680 (p(m) = least prime factor, p(prime) = itself).
 *
 * #463  G(n) = max{ m-n : m composite, n < m < n + p(m) }   (0 if no such m)
 *       s(n) = n - F(n),  F(n) = min_{m>n composite} (m - p(m))      (OEIS A401176)
 *       Question: does G(n) -> infinity?  Erdős [Er92e]: is n - F(n) ~ c sqrt(n)?
 * #680  K(n) = min{ k >= 1 : p(n+k) > k^2+1 }  (exception if none; only k with k^2+1 < n+k can work)
 *       c*(n) = max_{k>=1} log p(n+k) / sqrt(k): for C = 0, "exists k with p(n+k) > e^{c sqrt k}"
 *       holds iff c < c*(n).  c*(n) is computed exactly only when c*(n) <= CMAX.
 *
 * Segmented sieve of least prime factors; each segment of n-values [L-1, L-1+S) uses the window
 * m in [L-M, L+S+M) with M >= sqrt(X)+3, which contains every m that can matter
 * (any m with m - p(m) < n and m > n satisfies m <= n + sqrt(m)).  Segments are independent (OpenMP).
 * Usage: lpfstats X smallfile   (writes per-n values for n <= 100000 to smallfile)
 * Note: "cmin=1000000...@0" in the output means that no n of that range has c*(n) <= CMAX = 1.5.
 * Compile: cc -O2 -fopenmp lpfstats.c -o lpfstats -lm */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <omp.h>
#define NR 48
#define NC 8
#define CMAX 1.5
static const double CS[NC]={0.8,0.9,1.0,1.06,1.1,1.2,1.3,1.5};
typedef struct {
  uint64_t cnt;
  uint64_t Gmin, Gmin_n; double Grat_min; uint64_t Grat_n; uint64_t Gle[6];   /* G<=0,1,2,4,8,16 */
  double srat_min, srat_max; uint64_t srat_min_n, srat_max_n;
  uint64_t Kmax, Kmax_n, Kexc;
  uint64_t ccnt[NC]; double cmin; uint64_t cmin_n;
} rs_t;
static uint32_t *bp; static int nb; static uint64_t X; static uint64_t M;
static void rs_init(rs_t*r){ memset(r,0,sizeof *r); r->Gmin=UINT64_MAX; r->Grat_min=1e300; r->srat_min=1e300; r->srat_max=-1; r->cmin=1e300; }
static uint64_t lpf_td(uint64_t m){ if(m%2==0) return 2; for(uint64_t d=3; d*d<=m; d+=2) if(m%d==0) return d; return m; }
typedef struct { uint64_t n; double c; } nc_t;
static nc_t *lowc; static size_t nlowc=0, caplowc=0;
static uint64_t *exc; static size_t nexc=0, capexc=0;
int main(int argc,char**argv){
  X=strtoull(argv[1],0,10); FILE*small=fopen(argv[2],"w");
  M = (uint64_t)sqrt((double)X)+1100; if(M<2048) M=2048;
  uint64_t B0 = (uint64_t)sqrt((double)(X+2*M+(1<<22)))+2;
  char*c=calloc(B0+1,1); bp=malloc(4*(B0/2+10)); nb=0;
  for(uint64_t i=2;i<=B0;i++) if(!c[i]){ bp[nb++]=(uint32_t)i; for(uint64_t j=i*i;j<=B0;j+=i) c[j]=1; }
  const uint64_t S=1<<22;
  uint64_t nseg=(X-2)/S+1;   /* n from 2 to X */
  rs_t *glob=malloc(sizeof(rs_t)*NR); for(int i=0;i<NR;i++) rs_init(&glob[i]);
  #pragma omp parallel
  {
    uint64_t W=S+2*M;
    uint32_t *lp=malloc(4*W); uint64_t *best=malloc(8*W); int64_t *suf=malloc(8*(W+1));
    rs_t loc[NR]; for(int i=0;i<NR;i++) rs_init(&loc[i]);
    #pragma omp for schedule(dynamic,1)
    for(uint64_t sg=0;sg<nseg;sg++){
      uint64_t L=2+sg*S+1;                 /* n in [L-1, L-1+S) */
      uint64_t A = L>M+2? L-M : 2, Bw=L+S+M; uint64_t len=Bw-A;
      memset(lp,0,4*len);
      for(int t=0;t<nb;t++){ uint64_t p=bp[t]; if(p*p>=Bw) break; uint64_t st=(A+p-1)/p*p; if(st<p*p) st=p*p;
        for(uint64_t j=st;j<Bw;j+=p) if(!lp[j-A]) lp[j-A]=(uint32_t)p; }
      /* buckets for G: best[t-A] = largest composite m with m - p(m) = t */
      memset(best,0,8*len);
      for(uint64_t m=A;m<Bw;m++){ uint32_t p=lp[m-A]; if(!p) continue; uint64_t t=m-p; if(t>=A) best[t-A]=m; }
      /* suffix max of v(m) = p(m) - m over composites */
      suf[len]=INT64_MIN;
      for(int64_t i=(int64_t)len-1;i>=0;i--){ int64_t v = lp[i]? (int64_t)lp[i]-(int64_t)(A+i) : INT64_MIN; suf[i]= v>suf[i+1]? v:suf[i+1]; }
      uint64_t R=0; uint64_t n0=L-1, n1=L-1+S; if(n1>X+1) n1=X+1;
      for(uint64_t t=A;t+1<n0 && t<Bw;t++) if(best[t-A]>R) R=best[t-A];
      for(uint64_t n=n0;n<n1;n++){
        if(n>=1 && n-1>=A && best[n-1-A]>R) R=best[n-1-A];
        uint64_t G = R>n? R-n:0;
        int64_t s = (int64_t)n + suf[n+1-A];
        /* #680 K(n) */
        uint64_t K=0; int isexc=0;
        if(n%2==0) K=1; else {
          for(uint64_t k=1;;k++){ if(k*k+1>=n+k){ isexc=1; break; }
            uint64_t m=n+k; uint64_t p = (m<Bw)? (lp[m-A]? lp[m-A]:m) : lpf_td(m);
            if(p>k*k+1){ K=k; break; } } }
        /* #680 c*(n) */
        double bestc=0; int big=0;
        for(uint64_t k=1;;k++){ uint64_t m=n+k; uint64_t p=(m<Bw)?(lp[m-A]? lp[m-A]:m):lpf_td(m);
          double sk=sqrt((double)k); double v=log((double)p)/sk;
          if(v>CMAX){ big=1; break; }
          if(v>bestc) bestc=v;
          if(log((double)m)/sk<=bestc) break; }
        int r=63-__builtin_clzll(n); rs_t*q=&loc[r]; q->cnt++;
        if(G<q->Gmin){ q->Gmin=G; q->Gmin_n=n; }
        double gr=(double)G/sqrt((double)n); if(gr<q->Grat_min){ q->Grat_min=gr; q->Grat_n=n; }
        uint64_t th[6]={0,1,2,4,8,16}; for(int i=0;i<6;i++) if(G<=th[i]) q->Gle[i]++;
        double sr=(double)s/sqrt((double)n); if(sr<q->srat_min){ q->srat_min=sr; q->srat_min_n=n; } if(sr>q->srat_max){ q->srat_max=sr; q->srat_max_n=n; }
        if(isexc){ q->Kexc++;
          #pragma omp critical
          { if(nexc==capexc){ capexc=capexc?2*capexc:1024; exc=realloc(exc,8*capexc);} exc[nexc++]=n; } }
        else if(K>q->Kmax){ q->Kmax=K; q->Kmax_n=n; }
        if(!big){ for(int i=0;i<NC;i++) if(bestc<=CS[i]) q->ccnt[i]++;
          if(bestc<q->cmin){ q->cmin=bestc; q->cmin_n=n; }
          if(bestc<=1.1){
            #pragma omp critical
            { if(nlowc==caplowc){ caplowc=caplowc?2*caplowc:1024; lowc=realloc(lowc,sizeof(nc_t)*caplowc);} lowc[nlowc].n=n; lowc[nlowc].c=bestc; nlowc++; } } }
        if(n<=100000){
          #pragma omp critical
          fprintf(small,"%llu %llu %lld %llu %d %.9f %d\n",(unsigned long long)n,(unsigned long long)G,(long long)s,(unsigned long long)K,isexc,big?-1.0:bestc,big);
        }
      }
    }
    #pragma omp critical
    for(int i=0;i<NR;i++){ rs_t*g=&glob[i],*q=&loc[i]; if(!q->cnt) continue; g->cnt+=q->cnt;
      if(q->Gmin<g->Gmin||(q->Gmin==g->Gmin&&q->Gmin_n<g->Gmin_n)){ g->Gmin=q->Gmin; g->Gmin_n=q->Gmin_n; }
      if(q->Grat_min<g->Grat_min){ g->Grat_min=q->Grat_min; g->Grat_n=q->Grat_n; }
      for(int j=0;j<6;j++) g->Gle[j]+=q->Gle[j];
      if(q->srat_min<g->srat_min){ g->srat_min=q->srat_min; g->srat_min_n=q->srat_min_n; }
      if(q->srat_max>g->srat_max){ g->srat_max=q->srat_max; g->srat_max_n=q->srat_max_n; }
      if(q->Kmax>g->Kmax||(q->Kmax==g->Kmax&&q->Kmax_n<g->Kmax_n)){ g->Kmax=q->Kmax; g->Kmax_n=q->Kmax_n; }
      g->Kexc+=q->Kexc; for(int j=0;j<NC;j++) g->ccnt[j]+=q->ccnt[j];
      if(q->cmin<g->cmin){ g->cmin=q->cmin; g->cmin_n=q->cmin_n; } }
    free(lp); free(best); free(suf);
  }
  fclose(small);
  printf("X=%llu M=%llu\n",(unsigned long long)X,(unsigned long long)M);
  printf("# range [2^r,2^(r+1)) | count | #463: Gmin at n | min G/sqrt n at n | #G<=0,1,2,4,8,16 | min s/sqrt n at n | max s/sqrt n at n | #680: Kmax at n | #exceptions | #c*<=0.8,0.9,1.0,1.06,1.1,1.2,1.3,1.5 | min c* at n\n");
  for(int i=1;i<NR;i++){ rs_t*g=&glob[i]; if(!g->cnt) continue;
    printf("r=%d cnt=%llu | Gmin=%llu@%llu | Grat=%.4f@%llu | Gle=%llu,%llu,%llu,%llu,%llu,%llu | smin=%.4f@%llu | smax=%.4f@%llu | Kmax=%llu@%llu | exc=%llu | c=%llu,%llu,%llu,%llu,%llu,%llu,%llu,%llu | cmin=%.4f@%llu\n",
      i,(unsigned long long)g->cnt,(unsigned long long)g->Gmin,(unsigned long long)g->Gmin_n,g->Grat_min,(unsigned long long)g->Grat_n,
      (unsigned long long)g->Gle[0],(unsigned long long)g->Gle[1],(unsigned long long)g->Gle[2],(unsigned long long)g->Gle[3],(unsigned long long)g->Gle[4],(unsigned long long)g->Gle[5],
      g->srat_min,(unsigned long long)g->srat_min_n,g->srat_max,(unsigned long long)g->srat_max_n,(unsigned long long)g->Kmax,(unsigned long long)g->Kmax_n,(unsigned long long)g->Kexc,
      (unsigned long long)g->ccnt[0],(unsigned long long)g->ccnt[1],(unsigned long long)g->ccnt[2],(unsigned long long)g->ccnt[3],(unsigned long long)g->ccnt[4],(unsigned long long)g->ccnt[5],(unsigned long long)g->ccnt[6],(unsigned long long)g->ccnt[7],
      g->cmin,(unsigned long long)g->cmin_n); }
  printf("#680 exceptions (no k with p(n+k) > k^2+1), n <= X:");
  for(size_t i=0;i<nexc;i++) printf(" %llu",(unsigned long long)exc[i]); printf("\n");
  printf("#680 n >= 10^4 with c*(n) <= 1.1:\n");
  for(size_t i=0;i<nlowc;i++) if(lowc[i].n>=10000) printf("%llu %.6f\n",(unsigned long long)lowc[i].n,lowc[i].c);
  return 0;
}

/* Erdős #693: A = integers in [n, n^k] that have a divisor d with n < d < 2n.
 * For each n print max_i (a_{i+1} - a_i), the a_i where it is attained (first time),
 * and |A|.  Segmented byte map over [n, n^k]; segments run in parallel (OpenMP) and
 * their (first, last, max internal gap) are merged in order.
 * Usage: gaps693 k n1 n2 [step]   (n from n1 to n2; step>1 for sampling; step<0: n = n1*2^j)
 * Compile: cc -O2 -fopenmp gaps693.c -o gaps693 -lm */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <omp.h>
typedef struct { uint64_t first, last, gap, pos, cnt; } segres;
static void one(int k, uint64_t n){
  uint64_t hi=1; for(int i=0;i<k;i++) hi*=n;   /* n^k */
  uint64_t lo=n;
  const uint64_t S = 1<<22;
  uint64_t nseg = (hi-lo)/S+1;
  segres *R = calloc(nseg,sizeof(segres));
  #pragma omp parallel
  {
    uint8_t *b = malloc(S);
    #pragma omp for schedule(dynamic,1)
    for(uint64_t s=0;s<nseg;s++){
      uint64_t L=lo+s*S, H=L+S-1; if(H>hi) H=hi; uint64_t len=H-L+1;
      memset(b,0,len);
      for(uint64_t d=n+1; d<2*n; d++){
        uint64_t st = (L+d-1)/d*d;
        for(uint64_t j=st;j<=H;j+=d) b[j-L]=1;
      }
      segres r={0,0,0,0,0}; int have=0; uint64_t prev=0;
      for(uint64_t i=0;i<len;i++) if(b[i]){ uint64_t x=L+i; r.cnt++;
        if(!have){ r.first=x; have=1; } else if(x-prev>r.gap){ r.gap=x-prev; r.pos=prev; }
        prev=x; }
      r.last=prev; if(!have) r.first=0;
      R[s]=r;
    }
    free(b);
  }
  uint64_t gap=0,pos=0,cnt=0,prev=0; int have=0;
  for(uint64_t s=0;s<nseg;s++){ if(!R[s].cnt) continue; cnt+=R[s].cnt;
    if(have && R[s].first-prev>gap){ gap=R[s].first-prev; pos=prev; }
    if(R[s].gap>gap){ gap=R[s].gap; pos=R[s].pos; }
    prev=R[s].last; have=1; }
  printf("%d %llu %llu %llu %llu\n",k,(unsigned long long)n,(unsigned long long)gap,(unsigned long long)pos,(unsigned long long)cnt);
  fflush(stdout); free(R);
}
int main(int argc,char**argv){
  int k=atoi(argv[1]); uint64_t n1=strtoull(argv[2],0,10), n2=strtoull(argv[3],0,10);
  long step = argc>4? atol(argv[4]):1;
  if(step<0){ for(uint64_t n=n1;n<=n2;n*=2) one(k,n); }
  else for(uint64_t n=n1;n<=n2;n+=step) one(k,n);
  return 0;
}

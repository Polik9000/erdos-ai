/* Erdős–Selfridge classes of primes (Erdős problem #1055), sign = +1 (p+1) or -1 (p-1).
 * Class 1: every prime factor of p+sign is 2 or 3 (p=2 with sign -1: p-1 = 1 -> class 1).
 * Class r>1: 1 + max class of the prime factors of p+sign.
 * Output: number of primes <= checkpoints in each class, and the least prime in each class.
 * Usage: es_classes N sign      (N <= 4e9)
 * Memory: one nibble per odd number <= N (N/4 bytes).
 * Method: classes of p < 2^20 by trial division; then a segmented sieve:
 * for m = p+sign in a segment, divide out all primes <= sqrt(N+1) and record the max class;
 * the remaining cofactor (if > 1) is a single prime <= (N+1)/2 whose class is already known. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>

static uint8_t *cl;               /* nibble array, index q>>1 for odd q */
static int getc_(uint64_t q){ if(q==2) return 1; uint64_t i=q>>1; return (cl[i>>1]>>((i&1)*4))&15; }
static void setc_(uint64_t q,int c){ uint64_t i=q>>1; cl[i>>1]=(uint8_t)((cl[i>>1]&~(15<<((i&1)*4)))|(c<<((i&1)*4))); }

#define MAXC 16
int main(int argc,char**argv){
  uint64_t N = argc>1? strtoull(argv[1],0,10):1000000000ULL;
  int sign = argc>2? atoi(argv[2]):1;
  if(N>4000000000ULL){fprintf(stderr,"N too large\n");return 1;}
  cl = calloc(N/4+2,1); if(!cl){fprintf(stderr,"alloc\n");return 1;}
  uint64_t cnt[MAXC]={0}, least[MAXC]={0};
  uint64_t chk[]={1000ULL,10000ULL,100000ULL,1000000ULL,10000000ULL,100000000ULL,1000000000ULL,2000000000ULL,4000000000ULL};
  int nchk=sizeof chk/sizeof chk[0], ci=0;
  /* small primes up to B0 = 2^20 by simple sieve */
  uint64_t B0 = 1<<20; if(B0>N) B0=N;
  uint32_t R = (uint32_t)sqrt((double)N+2)+2;
  uint64_t SM = (B0>R?B0:R)+2;
  char *comp = calloc(SM+1,1);
  for(uint64_t i=2;i*i<=SM;i++) if(!comp[i]) for(uint64_t j=i*i;j<=SM;j+=i) comp[j]=1;
  uint32_t *bp = malloc(sizeof(uint32_t)*(SM/2+10)); int nb=0;
  for(uint64_t i=2;i<=SM;i++) if(!comp[i]) bp[nb++]=(uint32_t)i;
  int nbR=0; while(nbR<nb && bp[nbR]<=R) nbR++;
  #define RECORD(p,c) do{ while(ci<nchk && (p)>chk[ci]){ printf("x=%llu",(unsigned long long)chk[ci]); for(int r=1;r<MAXC;r++) printf(" %llu",(unsigned long long)cnt[r]); printf("\n"); ci++; } cnt[c]++; if(!least[c]) least[c]=(p); }while(0)
  /* trial division for p <= B0 */
  for(int t=0;t<nb && bp[t]<=B0;t++){
    uint64_t p=bp[t]; uint64_t m = p+sign; int c, big=0, mx=0;
    if(p<=3){ if(p==3) setc_(3,1); RECORD(p,1); continue; }  /* 2+1=3, 2-1=1, 3+1=4, 3-1=2: class 1 */
    for(int s=0;s<nb && (uint64_t)bp[s]*bp[s]<=m;s++){
      uint64_t q=bp[s]; if(m%q==0){ int cq=getc_(q); if(q>3) big=1; if(cq>mx) mx=cq; while(m%q==0) m/=q; } }
    if(m>1){ if(m>3) big=1; int cq=getc_(m); if(cq==0){fprintf(stderr,"unknown class %llu\n",(unsigned long long)m);return 2;} if(cq>mx) mx=cq; }
    c = big? mx+1 : 1;
    if(c>=MAXC){fprintf(stderr,"class overflow\n");return 3;}
    if(p!=2) setc_(p,c);
    RECORD(p,c);
  }
  /* segmented part */
  const uint64_t S = 1<<22;
  uint8_t *isc = malloc(S); uint32_t *rem = malloc(4*S); uint8_t *mx = malloc(S); uint8_t *big = malloc(S);
  for(uint64_t L=B0+1; L<=N; L+=S){
    uint64_t H = L+S-1; if(H>N) H=N; uint64_t len=H-L+1;
    memset(isc,0,len);
    for(int t=0;t<nbR;t++){ uint64_t q=bp[t]; if(q*q>H) break; uint64_t st=((L+q-1)/q)*q; if(st<q*q) st=q*q; for(uint64_t j=st;j<=H;j+=q) isc[j-L]=1; }
    /* m = p+sign ranges over [L+sign, H+sign] */
    uint64_t mL = L+sign;
    for(uint64_t i=0;i<len;i++){ rem[i]=(uint32_t)(mL+i); mx[i]=0; big[i]=0; }
    for(int t=0;t<nbR;t++){ uint64_t q=bp[t]; int cq=getc_(q);
      uint64_t st=((mL+q-1)/q)*q;
      for(uint64_t j=st;j<mL+len;j+=q){ uint64_t i=j-mL; if(isc[i]) continue;
        do rem[i]/=q; while(rem[i]%q==0);
        if(cq>mx[i]) mx[i]=cq; if(q>3) big[i]=1; } }
    for(uint64_t i=0;i<len;i++){ if(isc[i]) continue; uint64_t p=L+i; if(!(p&1)) continue;
      uint64_t r=rem[i]; int m_=mx[i], b=big[i];
      if(r>1){ int cq=getc_(r); if(cq==0){fprintf(stderr,"unknown class of cofactor %llu (p=%llu)\n",(unsigned long long)r,(unsigned long long)p);return 2;} if(cq>m_) m_=cq; b=1; }
      int c = b? m_+1:1; if(c>=MAXC){fprintf(stderr,"class overflow\n");return 3;}
      setc_(p,c); RECORD(p,c); }
  }
  while(ci<nchk && N>=chk[ci]){ printf("x=%llu",(unsigned long long)chk[ci]); for(int r=1;r<MAXC;r++) printf(" %llu",(unsigned long long)cnt[r]); printf("\n"); ci++; }
  printf("N=%llu sign=%d\n",(unsigned long long)N,sign);
  for(int r=1;r<MAXC;r++) if(cnt[r]) printf("class %d: count %llu least %llu\n",r,(unsigned long long)cnt[r],(unsigned long long)least[r]);
  return 0;
}

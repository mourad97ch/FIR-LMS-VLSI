#include "cross_lms.h"
#include <fstream>
#include <iostream>
int main(){
 std::ifstream f("vectors.txt");if(!f){std::cerr<<"missing common vectors";return 1;}
 std::ofstream out("cross_hls_results.csv");out<<"n,y_raw,e_raw,w0_raw,w1_raw,w2_raw,w3_raw,w4_raw\n";
 long long xi,di,yhi,ylo,ei,expected[5];int n=0,errors=0;
 while(f>>xi>>di>>yhi>>ylo>>ei>>expected[0]>>expected[1]>>expected[2]>>expected[3]>>expected[4]){
  y_t y;q_t e,w0,w1,w2,w3,w4;
  cross_lms(q_t(xi),q_t(di),y,e,w0,w1,w2,w3,w4);
  q_t w[5]={w0,w1,w2,w3,w4};long long ey=yhi*65536+ylo;
  bool bad=y.to_int64()!=ey || e.to_int64()!=ei;
  for(int k=0;k<5;++k)bad=bad || w[k].to_int64()!=expected[k];
  if(bad){++errors;if(errors<5)std::cerr<<"mismatch "<<n<<" y "<<y<<" vs "<<ey<<"\n";}
  out<<n<<","<<y.to_int64()<<","<<e.to_int64();for(int k=0;k<5;++k)out<<","<<w[k].to_int64();out<<"\n";++n;
 }
 std::cout<<"CROSS_HLS_CHECK samples="<<n<<" errors="<<errors<<"\n";
 if(n!=2000 || errors!=0)return 1;
 std::cout<<"CROSS_HLS_PASS_COMMON_REFERENCE\n";return 0;
}

#include "cross_lms.h"
// Controlled normalization of the Lab A conventional FIR/LMS, N=5, all samples adapt.
// Integers represent Fix16,14; no ap_fixed implicit truncation or modular overflow.
template<int SHIFT> static q_t round_sat(ap_int<48> v) {
#pragma HLS INLINE
    ap_int<49> wide=v;
    ap_int<49> mag=(wide<0)?ap_int<49>(-wide):wide;
    if (SHIFT>0) mag += ap_int<49>(1) << (SHIFT-1);
    ap_int<49> rounded=mag >> SHIFT;
    if (wide<0) rounded=-rounded;
    if (rounded>32767) return 32767;
    if (rounded< -32768) return -32768;
    return q_t(rounded);
}
void cross_lms(q_t x,q_t d,y_t &y,q_t &e,q_t &w0,q_t &w1,q_t &w2,q_t &w3,q_t &w4) {
    static q_t history[4]={0,0,0,0};
    q_t taps[5]={x,history[0],history[1],history[2],history[3]};
    static q_t state_w[5]={0,0,0,0,0};
    ap_int<32> p[5];q_t next[5];
#pragma HLS ARRAY_PARTITION variable=taps complete
#pragma HLS ARRAY_PARTITION variable=history complete
#pragma HLS ARRAY_PARTITION variable=state_w complete
#pragma HLS ARRAY_PARTITION variable=p complete
#pragma HLS ARRAY_PARTITION variable=next complete
#ifdef FULL_PARALLEL
#pragma HLS PIPELINE II=2
#endif
    PRODUCTS:for(int k=0;k<5;++k){
#ifdef FULL_PARALLEL
#pragma HLS UNROLL
#endif
        p[k]=ap_int<32>(taps[k])*ap_int<32>(state_w[k]);
    }
    y_t acc=0;
#ifdef FULL_PARALLEL
    // Lab A E2 tree idea, retaining all 32/28 product and 36/28 sum bits.
    acc=(y_t(p[0])+y_t(p[1]))+(y_t(p[2])+y_t(p[3]))+y_t(p[4]);
#else
    ACCUMULATE:for(int k=0;k<5;++k) acc+=y_t(p[k]);
#endif
    q_t yq=round_sat<14>(ap_int<48>(acc));
    ap_int<17> diff=ap_int<17>(d)-ap_int<17>(yq);
    q_t error;if(diff>32767)error=32767;else if(diff< -32768)error=-32768;else error=q_t(diff);
    ADAPT:for(int k=0;k<5;++k){
#ifdef FULL_PARALLEL
#pragma HLS UNROLL
#endif
        ap_int<32> correction=ap_int<32>(error)*ap_int<32>(taps[k]);
        ap_int<48> update=(ap_int<48>(state_w[k])<<16)+ap_int<48>(correction);
        next[k]=round_sat<16>(update);
    }
    UPDATE:for(int k=0;k<5;++k){
#ifdef FULL_PARALLEL
#pragma HLS UNROLL
#endif
        state_w[k]=next[k];
    }
    y=acc;e=error;w0=next[0];w1=next[1];w2=next[2];w3=next[3];w4=next[4];
    // Explicit snapshot prevents an in-place history read/write ambiguity.
    history[3]=history[2];history[2]=history[1];history[1]=history[0];history[0]=x;
}

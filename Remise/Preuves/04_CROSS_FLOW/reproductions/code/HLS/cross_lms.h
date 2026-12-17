#pragma once
#include <ap_int.h>
typedef ap_int<16> q_t;
typedef ap_int<36> y_t;
void cross_lms(q_t x,q_t d,y_t &y,q_t &e,q_t &w0,q_t &w1,q_t &w2,q_t &w3,q_t &w4);

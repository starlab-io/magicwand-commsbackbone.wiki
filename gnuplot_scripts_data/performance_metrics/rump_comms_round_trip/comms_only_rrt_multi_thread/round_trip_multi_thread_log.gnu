set terminal png enhanced font "arial,10" fontscale 1.0 size 600, 400 
set output 'multi_thread_comms_round_trip_log.png'
set title "PVM<->Rump. Multi-Thread Comms. Round Trip Times (RTTs)" font ",10"
set xlabel 'Trial Number'
set ylabel 'log(RTT) [ms]'
set nokey
set xrange [1:1111]
set xtics (1,100,200,300,400,500,600,700,800,900,1000,1111)

set arrow from 1,0 to 1111,0 nohead

set arrow from 500,0.5 to 500,0.75 head filled size screen 0.025,30,45 
set arrow from 500,-0.5 to 500,-0.75 head filled size screen 0.025,30,45 

set obj 10 rect back from 350,-0.5 to 650,0.0 fc rgb "gold" 
set label "0.03 < T < 1 (ms)" at 400,-0.25

set obj 11 rect back from 350,0.0 to 650,0.5 fc rgb "gold" 
set label "1 < T < 32 (ms)" at 400,0.25

stats 'multi_thread_comms_round_trip.dat' using 2
set label gprintf("MAX = %1.2f msec", (STATS_max/1000000.0)) at 50,0.75 
set label gprintf("MIN = %1.2f msec", (STATS_min/1000000.0)) at 50,0.50
set label gprintf("AV = %1.2f msec", (STATS_mean/1000000.0)) at 750,0.75
set label gprintf("STD DEV = %1.2f msec", (STATS_stddev/1000000.0)) at 750,0.50

plot 'multi_thread_comms_round_trip.dat' using 1:(log10($2/1000000.0)) ls 1 ps 0.5 pt 7


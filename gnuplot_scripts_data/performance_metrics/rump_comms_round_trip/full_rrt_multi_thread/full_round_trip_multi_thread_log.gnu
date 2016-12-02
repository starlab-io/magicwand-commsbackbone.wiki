set terminal png enhanced font "arial,10" fontscale 1.0 size 600, 400 
set output 'full_round_trip_multi_thread_log.png'
set title "PVM<->Rump. Multi-Thread Comms. Full Round Trip Times (RTTs)" font ",10"
set xlabel 'Trial Number'
set ylabel 'log(RTT) [ms]'
set nokey
set xrange [1:600]
set xtics (1,50,100,150,200,250,300,350,400,450,500,550,600)

set arrow from 1,0 to 600,0 nohead

set arrow from 300,0.5 to 300,0.75 head filled size screen 0.025,30,45 
set arrow from 300,-0.5 to 300,-0.75 head filled size screen 0.025,30,45 

set obj 10 rect back from 200,-0.5 to 400,0.0 fc rgb "gold" 
set label "0.03 < T < 1 (ms)" at 250,-0.25

set obj 11 rect back from 200,0.0 to 400,0.5 fc rgb "gold" 
set label "1 < T < 316 (ms)" at 250,0.25

stats 'full_round_trip_multi_thread.dat' using 2
set label gprintf("MAX = %1.2f msec", (STATS_max/1000000.0)) at 25,2.00 
set label gprintf("MIN = %1.2f msec", (STATS_min/1000000.0)) at 25,1.75
set label gprintf("AV = %1.2f msec", (STATS_mean/1000000.0)) at 400,2.00
set label gprintf("STD DEV = %1.2f msec", (STATS_stddev/1000000.0)) at 400,1.75

plot 'full_round_trip_multi_thread.dat' using 1:(log10($2/1000000.0)) ls 1 ps 0.5 pt 7


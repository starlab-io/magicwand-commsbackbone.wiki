set terminal png enhanced font "arial,10" fontscale 1.0 size 600, 400 
set output 'multi_thread_comms_round_trip_linear.png'
set title "PVM<->Rump. Multi-Thread Comms. Round Trip Times (RTTs)" font ",10"
set xlabel 'Trial Number'
set ylabel 'RTT [ms]'
set nokey
set xrange [1:1111]
set xtics (1,100,200,300,400,500,600,700,800,900,1000,1111)

stats 'multi_thread_comms_round_trip.dat' using 2
set label gprintf("MAX = %1.2f msec", (STATS_max/1000000.0)) at 50,18.0 
set label gprintf("MIN = %1.2f msec", (STATS_min/1000000.0)) at 50,16.0
set label gprintf("AV = %1.2f msec", (STATS_mean/1000000.0)) at 750,18.0
set label gprintf("STD DEV = %1.2f msec", (STATS_stddev/1000000.0)) at 750,16.0

plot 'multi_thread_comms_round_trip.dat' using 1:(($2/1000000.0)) ls 1 ps 0.5 pt 7


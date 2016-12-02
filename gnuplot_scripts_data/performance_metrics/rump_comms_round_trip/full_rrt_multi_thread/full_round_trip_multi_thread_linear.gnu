set terminal png enhanced font "arial,10" fontscale 1.0 size 600, 400 
set output 'full_round_trip_multi_thread_linear.png'
set title "PVM<->Rump. Multi-Thread Comms. Full Round Trip Times (RTTs)" font ",10"
set xlabel 'Trial Number'
set ylabel 'RTT [ms]'
set nokey
set xrange [1:600]
set xtics (1,100,200,300,400,500,600)

stats 'full_round_trip_multi_thread.dat' using 2
set label gprintf("MAX = %1.2f msec", (STATS_max/1000000.0)) at 50,180.0 
set label gprintf("MIN = %1.2f msec", (STATS_min/1000000.0)) at 50,165.0
set label gprintf("AV = %1.2f msec", (STATS_mean/1000000.0)) at 750,180.0
set label gprintf("STD DEV = %1.2f msec", (STATS_stddev/1000000.0)) at 750,165.0

plot 'full_round_trip_multi_thread.dat' using 1:(($2/1000000.0)) ls 1 ps 0.5 pt 7


reset

set terminal png enhanced font "arial,10" fontscale 1.0 size 900, 600
set output 'raw_tcp_ip_vs_tcp_ip_over_INS.png'
set title "TCP/IP comparison: raw VS. INS" font ",10"
set xlabel 'Size (bytes)'
set ylabel 'Request Time [ms]'
set xrange [0:1000000]
set yrange [0:170]

set key box

stats 'raw.dat' prefix "RAW"
stats 'rump.dat' prefix "RUMP"

set label 1 gprintf("MIN = %g msec", RUMP_min_y )  at 50000, 40.0000, 0
set label 2 gprintf("MAX = %g msec", RUMP_max_y )  at 800000, 140, 0

set label 3 gprintf("MIN = %g msec", RAW_min_y )  at 50000, 3.0000, 0
set label 4 gprintf("MAX = %g msec", RAW_max_y )  at 800000, 60, 0


plot 'raw.dat' with lines lw 3 linecolor rgb "blue" title "TCP/IP", 'rump.dat' with lines lw 3 linecolor rgb "red" title "INS"

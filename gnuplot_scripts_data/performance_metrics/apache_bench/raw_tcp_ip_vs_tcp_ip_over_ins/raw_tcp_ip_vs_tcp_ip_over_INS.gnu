reset

set terminal png enhanced font "arial,10" fontscale 1.0 size 900, 600
set output 'raw_tcp_ip_vs_tcp_ip_over_INS.png'
set title "TCP/IP comparison: raw VS. INS" font ",10"
set xlabel 'Size (bytes)'
set ylabel 'Request Time [ms]'
set xrange [1:1000000]

set key box

stats 'raw.dat' prefix "RAW"
stats 'rump.dat' prefix "RUMP"

set label 1 gprintf("MIN = %g msec", RUMP_min_y )  at 50000.0, 50.0000, 0.00000
set label 2 gprintf("MAX = %g msec", RUMP_max_y )  at 850000., 700.000, 0.00000

set label 3 gprintf("MIN = %g msec", RAW_min_y )  at 50000.0, 1.50000, 0.00000
set label 4 gprintf("MAX = %g msec", RAW_max_y )  at 850000., 4.00000, 0.00000

set logscale y

plot 'raw.dat' with lines lw 3 linecolor rgb "blue" title "TCP/IP", 'rump.dat' with lines lw 3 linecolor rgb "red" title "INS"
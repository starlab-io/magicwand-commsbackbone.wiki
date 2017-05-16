reset

x_min = 0
x_max = 5000000

y_min = 0
y_max = 900

avg_page_size = 2602000

set terminal png enhanced font "arial,10" fontscale 1.0 size 900, 600
set output 'batch_sync.png'
set title "TCP/IP comparison: raw VS. INS" font ",10"
set xlabel 'Size (bytes)'
set ylabel 'Request Time [ms]'
set xrange [x_min:x_max]
set yrange [y_min:y_max]

set key box

stats './results/raw.dat' prefix "RAW"
stats './results/batch_sync.dat' prefix "RUMP"

set arrow from avg_page_size,y_min to avg_page_size,y_max nohead dt "."

#set label 1 gprintf("MIN = %g msec", RUMP_min_y )  at 50000, 40.0000, 0
#set label 2 gprintf("MAX = %g msec", RUMP_max_y )  at 800000, 140, 0

#set label 3 gprintf("MIN = %g msec", RAW_min_y )  at 50000, 3.0000, 0
#set label 4 gprintf("MAX = %g msec", RAW_max_y )  at 800000, 60, 0


plot './results/raw.dat' with lines lw 3 linecolor rgb "blue" title "TCP/IP", './results/batch_sync.dat' with lines lw 3 linecolor rgb "red" title "INS"

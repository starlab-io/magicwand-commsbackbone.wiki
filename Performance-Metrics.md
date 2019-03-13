#Current performance metrics

## Concurrent Performance

Most recent measurement of the INS performance after increasing the size of the ring buffer, commit: 1e402ec6935d54a2fa81436fce6618b8c7357eac

[[images/performance_metrics/raw_vs_rump_3_13_2019.png]]<BR>

## Non Concurrent Performance

Percentage of requests served within a certain time:

```
Command used:
ab -n 10000 -c 1 "http://<IP_ADDRESS>/"
```
Percentage of the requests served within a certain time (ms)

| Percentage | Time (ms) <br> INS | Time (ms) <br> non INS |
| ---------- | ------------------ | -----------------------|
| 50%        | 2                 | 1                      |
| 66%        | 2                 | 1                      |
| 75%        | 2                 | 1                      |
| 80%        | 2                 | 1                      |
| 90%        | 2                 | 1                      |
| 95%        | 2                 | 1                      |
| 98%        | 3                 | 1                      |
| 99%        | 5                 | 1                      |
| 100%       | 13                | 3                      |


---

This graph shows how apache running within a xen pv guest inside a docker container performs with
and without the INS.  Based on the slope of the linear model equation, the INS adds about
1.6ms of overhead per level of concurrency.  The measured overhead at concurrency level 1 is 21ms.
This data was collected using apache bench software with a sample size of 20000.

[[images/performance_metrics/raw_vs_rump_8_20_2018.png]]<BR>


This is a graph of raw vs rump file send times (no concurrency) as of 8/20/2018

[[images/performance_metrics/raw_tcp_ip_vs_tcp_ip_over_INS_8_20_2018.png]]<BR>


Improved ab time distribution with no concurrency( after defer_accept_timout fix ):

Percentage of requests served within a certain time:

| Percentage | Time (ms) <br> INS | Time (ms) <br> non INS |
| ---------- | ------------------ | -----------------------|
| 50%        | 20                 | 1                      |
| 66%        | 21                 | 1                      |
| 75%        | 21                 | 1                      |
| 80%        | 21                 | 1                      |
| 90%        | 21                 | 1                      |
| 95%        | 21                 | 1                      |
| 98%        | 21                 | 1                      |
| 99%        | 21                 | 1                      |
| 100%       | 21                 | 3                      |


ab time distribution with no concurrency( before defer_accept_timeout fix ):

Percentage of requests served within a certain time:

| Percentage | Time (ms) <br> INS | Time (ms) <br> non INS |
| ---------- | ------------------ | -----------------------|
| 50%        | 60                 | 1                      |
| 66%        | 60                 | 1                      |
| 75%        | 60                 | 1                      |
| 80%        | 61                 | 2                      |
| 90%        | 61                 | 2                      |
| 95%        | 61                 | 2                      |
| 98%        | 61                 | 2                      |
| 99%        | 61                 | 2                      |
| 100%       | 1061               | 3                      |

---


## Apache Bench Results
### AB Running for 30 Seconds no concurrency ( non- ins )
[[images/performance_metrics/raw_1_c.png]]<BR>
This graph shows the AB results of running

### AB Running for 30 Seconds no concurrency ( ins )
[[images/performance_metrics/rump_1_c.png]]<BR>

Current (11-17-16) performance metrics based on multiple-write stress test. Plot shows degregation in third bar.
[[images/performance_metrics/mark_ratios.png]]

Plot displaying Rump spin-up times.  Spurious values due to test script hanging.
[[images/performance_metrics/rump_start_times.png]]<BR>

Date: 11-28-16<BR>

On the **performance_tests** branch, an effective single-thread mode has been accomplished by hard-wiring the code in **xenevent.c**.  This was done to emulate a main-thread-only version of the Rump Comms module and to approximate performance improvements.  Presently, the schedule yield calls are suppressed in the message dispatcher, and all requests are dispatched/processed in the main thread, thereby bypassing the queueing/dequeueing of work items and thread signaling.  As a processing convenience, a thread index is used as a dummy pass-through mechanism.<BR>

The plots below show round trip times (RTTs) between the PVM-side and the Rump-UK-side. A RTT measures the time elapsed between a request being sent to the Rump UK from the PVM and the reception of a response to the same request. The measurements isolate on the communications.  Accordingly, measurements are made in the character device driver on the PVM, and do not measure time the PVM user-space components spend processing.  The results show that the main-thread-only version has reduced RTTs by orders of magnitude.<BR>

[[images/performance_metrics/rump_comms_round_trip_linear.png]]<BR>
[[images/performance_metrics/rump_comms_round_trip_log.png]]

Date: 11-30-16<BR>

On the **performance_tests** branch, the full multi-threaded functionality has been restored to **xenevent.c** and the **xenevent** Rump application at large.  This was accomplished by inserting logic to select 1 of 2 yielding mechanisms, depending on the socket interface call.  Other than this workaround, this version is identical to the original multi-threaded version.<BR>

The plots below follow the same pattern as the plots uploaded to this page on **11-28-16**, and show round trip times (RTTs) between the PVM-side and the Rump-UK-side. Again, a RTT measures the time elapsed between a request being sent to the Rump UK from the PVM and the reception of a response to the same request. And as before, the measurements isolate on the communications.  Accordingly, measurements are made in the character device driver on the PVM, and do not measure time the PVM user-space components spend processing.<BR>  

The plots show the schedule-yield-switching version performs only slightly more slowly than the main-thread-only version.  Specifically, the multi-thread/main-thread ratios for the average and minimum statistics are **0.13:0.12** and **0.04:0.03**, respectively.  The plots also show that the readings are bit wilder in the multi-thread case, as the standard deviation ratio here is **0.73:0.46** and the ratio between maximum values is **19.46:5.99** (approximately 3).  Finally, taking a cursory look at the log plot of the multi-thread RTTs, it is evident there are only approximately 20 RTT points above the line marking the 1 millisecond threshold. Comparing this statistic to the number of trials, 1111, accounts for 1.8% of the RTTs.  Taking it a step further, it can be seen from the linear plot that all but 3 of the 1.8%  belong to the range, \[30,40\](ms).<BR>

[[images/performance_metrics/multi_thread_comms_round_trip_linear.png]]<BR>
[[images/performance_metrics/multi_thread_comms_round_trip_log.png]]<BR>

Date: 12-01-16<BR>

On the **performance_tests** branch with yield-switching and full multi-threaded functionality, measurements were made of full RRTs that include processing time spent on the PVM side by the user-space TCP/IP application. Plots for tests are given below.  The plots follow the same pattern as those posted on **11-28/11-30**.  The visualization quality of the linear plot is blown by an outlier taking the maximum value of 192.66 msec, a good 4 orders of magnitude larger than the main RTT grouping between 0.1 msecs and 0.04 msec.  (If this value were removed from the computations, the average would drop to 0.104 msec, and align with averages reported on **11-28/11-30**.) <BR>  

The visualization integrity of the log plot, however, is somewhat insensitive to such outliers, and shows a refined spread in the RTTs.  It can be seen in this plot there are but two values above the line marking 1 msec.  Below the line, there are only 10 RTTs popcorning off the main grouping belonging to the RTT interval, [0.04,0.1]. <BR>

[[images/performance_metrics/full_round_trip_multi_thread_linear.png]]<BR>
[[images/performance_metrics/full_round_trip_multi_thread_log.png]]<BR>


Date: 3-02-17<BR>

The following graph shows the average time required to serve web pages of varying sizes from 1byte to 1MB.

Each point on the graph represents the average time taken for a web page of size x to be served.  The top line in red represents the time to serve webpages over the INS while the bottom line shows the time taken to serve the same amount of data over the TCP/IP stack.


[[images/performance_metrics/raw_tcp_ip_vs_tcp_ip_over_INS.png]]<BR>

Date: 8-15-17<BR>

Results of the apache_bench, comparing PVM and HVM performance.

Test was conducted over the network, through the INS.

[[images/performance_metrics/pvm_vs_hvm.png]]<BR>

Results for apache bench being run with concurrency level one for 30 seconds:


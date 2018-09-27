
When running apache on the protected vm over the INS the overhead cost can be summarized by the linear function y = 1.7x + 21 where x is the number of concurrent requests and y is the time in milliseconds.  This is what we are hoping to improve.

## Theories
1. Ring buffer is getting saturated  --> 
* Stephano did work with PV calls and networking.  Changes may not be upstreamed yet, but it sounds like he was doing exactly what we're doing, but with DOM0 His lessons learned most likely will apply nicely to us
* Poll calls 64 x a scond + 800 connections worth of connect, recv, send calls with each one triggering an interrupt via event channel could be causing the channel to be bogged down
* Johnathan Kreekmore suggested Iperf to track the performance using different packet sizes, this will help us determine if issue is latency issue
* What he did in his router work was to have the ring buffer only process calls in batches or send an interrupt every x number of calls
* INCREASE message size to see if we can decrease the total number of messages, even if we can cut them in half, if the shmeme channel is the bottleneck, that should double performance right?
2. Code is blocking unnecessarily somewhere
3. Requests are getting processed out of order resulting in thread starvation
4. Rump Unikernel is being pushed to it's limits with so many threads (it only has one processor)

## Findings
* mwsocket_read is taking > 1 second to return sometimes on accept calls, I am looking into this.
* xe_net_defer_accept_socket is returning even when data was not found on the socket, this is because the function that checks for data on the socket is returning invalid results
* Defer accept is taking around 20ms to return in single concurrency conditions whereas accept takes between 1 and 13 ms with most requests taking a little over 1 ms to return.

### Apache Performance Without Defer Accept ( no ins )
```
ab -n 10000 -c 800 "http://10.30.30.66/"
Percentage of the requests served within a certain time (ms)
  50%     13
  66%     13
  75%     14
  80%     15
  90%     18
  95%    438
  98%   1705
  99%   1742
 100%   3362 (longest request)

```

### Apache Performance with Defer Accept ( no ins )
```
With Defer Accept
Percentage of the requests served within a certain time (ms)
  50%     10
  66%     10
  75%     10
  80%     11
  90%     11
  95%     16
  98%    241
  99%    878
 100%    908 (longest request)
```

## Xen performance tools
```
xl sched-credit
xl top
xenperf
xentrace
```

## trace-cmd tutorial
Our module is named mwcomms so a 
```
$ sudo trace-cmd start \
    -p function_graph \
    -l :mod:mwcomms \
    -n mw_xen_response_available \
    -n mw_xen_get_next_response \
    -n mwsocket_find_active_request_by_id \
    -n mwsocket_postproc_no_context \
    -n mwsocket_postproc_emit_netflow \
    -n mw_xen_mark_response_consumed \
    -n mw_xen_response_available \
    -n mwsocket_destroy_active_request \
    -n mwsocket_destroy_active_request \
    -n mw_xen_reap_dead_ins \
    -n mwsocket_create_active_request \
    -n  mw_netflow_consumer_exists \
    -n  mwsocket_put_sockinst \
    -n  mwsocket_get_sockinst \
    -n  mwsocket_send_request.constprop.11 \
    -n mw_xen_irq_event_handler \
    -n mw_xen_get_next_request_slot \
    -n mw_xen_release_request \
    -n mw_xen_get_ins_from_domid \
    -n mwsocket_event_cb
```
This is a very useful command that will filter the log for only functions that took longer than 10ms to complete
```
$ cat trace_pipe test.txt | grep -E "[@$]|[[:space:]]\*[[:space:]]"
```

From this I can see that mwsocket reads are taking a long time, let me enable tracing and see what's going on
in user space when this is happening.
```
$ trace-cmd start \
    -p function_graph \
    -g mwsocket_read \
    -l :mod:mwcomms

```
To view the trace buffer:
```
$ sudo trace-cmd show
```
```
$ sudo trace-cmd profile -l :mod:mwcomms
```

```
Time measurements include these symbols for easy reference:  Taken from:
https://raw.githubusercontent.com/torvalds/linux/v4.4/Documentation/trace/ftrace.txt
	  '$' - greater than 1 second
	  '@' - greater than 100 milisecond
	  '*' - greater than 10 milisecond
	  '#' - greater than 1000 microsecond
	  '!' - greater than 100 microsecond
	  '+' - greater than 10 microsecond
	  ' ' - less than or equal to 10 microsecond.
```
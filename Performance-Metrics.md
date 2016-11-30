Current (11-17-16) performance metrics based on multiple-write stress test. Plot shows degregation in third bar.
[[images/performance_metrics/mark_ratios.png]]

Plot displaying Rump spin-up times.  Spurious values due to test script hanging.
[[images/performance_metrics/rump_start_times.png]]<BR>

Date: 11-28-16<BR>

On the **performance_tests** branch, an effective single-thread mode has been accomplished by hard-wiring the code in **xenevent.c**.  This was done to emulate a main-thread-only version of the Rump Comms module and to approximate performance improvements.  Presently, the schedule yield calls are suppressed in the message dispatcher, and all requests are dispatched/processed in the main thread, thereby bypassing the queueing/dequeueing of work items and thread signaling.  As a processing convenience, a thread index is used as a dummy pass-through mechanism.<BR>

The plots below show round trip times (RTTs) between the PVM-side and the Rump-UK-side. A RTT measures the time elapsed between a request being sent to the Rump UK from the PVM and the reception of a response to the same request. The measurements isolate on the communications.  Accordingly, measurments are made in the character device driver on the PVM, and do not measure time the PVM user-space components spend processing.  The results show that the main-thread-only version has reduced RTTs by orders of magnitude.<BR>

[[images/performance_metrics/rump_comms_round_trip_linear.png]]<BR>
[[images/performance_metrics/rump_comms_round_trip_log.png]]

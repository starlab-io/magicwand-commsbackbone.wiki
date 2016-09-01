This document specifies the key requirements for the communication channel used between components running on different virtual machines on a MAGICWAND monitored/protected host.  This document defines no requirements for communication between components running on the same virtual machine.

# Components That Use This Communication Channel

The primary use of this comm channel is to deliver telemetry data from a monitored "thing" (instrumented application, instrumented unikernel(s), kernel module, system performance metrics capture tool) to the telemetry collector running in a separate virtual machine instance on the same node.  The requirements around the capture and delivery of telemetry data are primary in the requirements for the comm channel.

If the model manipulation components (construction and comparison) run in a virtual machine that is isolated from the telemetry collector, the comm channel may be used to deliver telemetry data to the model manipulation VM.

The comm channel may also be used to deliver notification from the model comparison component to a response component running in a separate virtual machine.

# Operating Contexts

The comm channel implementation MUST support at least the following execution contexts:
 * dom0
 * domU
   * Unikernels
     * NetBSD rump kernel
   * Linux "userland" applications
   * Linux kernel

## Use Cases
These are the primary usage scenarios for the comm channel.
**NOTE: If an expected usage scenario is missing from this section, please let Scott Wimer know.**

### Telemetry Source to Telemetry Collector
There are two basic categories of Telemetry Sources.  The first consists of "instrumentation" added to a "program" (userland application, kernel, kernel module, network stack, or userland library) designed to capture information about the execution of the program including, potentially, information about the execution context of the program.  The second type of Telemetry Source is a standalone program that monitors (either on an event basis or periodically) other resources and reports what it sees.  Both sorts of Telemetry Sources deliver data to the Telemetry Collector(s).

For MAGICWAND, the primary concern for this type of message is that the Telemetry Sources have as little performance impact as possible.  These messages are not particularly latency sensitive.  This channel is expected to carry a substantial amount of data.

### Netfilter Hook to Unikernel IP-Stack
Packets received by the underlying host can be delivered to unikernels via a netfilter hook that writes the packet to a comm channel between the underlying host IP stack and a listening unikernel or unikernel dispatcher (the dispatcher would be needed if different IP sessions are being handled by different unikernel instances).

For MAGICWAND, the primary concern for this type of message is that the comm channel introduce as little latency as possible.  These messages are primarily latency sensitive.  The bandwidth needs of this channel should preferably be on the order of what the host's network connection supports.

### Model Comparator to Response Actuator
Once a decision has been made about an action to take by the Model Comparator, It needs to communicate the decision to the Response Actuator.

For MAGICWAND, the primary concern for this type of message is that these messages have low latency.  They are not expected to have significant bandwidth requirements.

# Message Requirements

The comm channel SHOULD be message oriented.  While the comm channel may be built on a byte-stream, and may optionally present a byte-stream style interface to its users, it MUST also provide a message-oriented interface.

## Message Format and Structure

The messages written over the comm channel SHALL use TLV (Type, Length, Value) as their basic structure.  The `Type` and `Length` values will be specified by the first 32 bits (big endian) of the message.  The Type field is further divided with the first two bits reserved to provide different size semantics for optional support for huge messages (up to 128MB in size).


### Normal Message

The normal message is required.  The normal message has a maximum value size of 1 MB.
 * First two bits must be set to:  `00`
 * Next 10 bits specify message type
 * 20 bits for message size

```
12345678 12345678 12345678 12345678
00tttttt ttttssss ssssssss ssssssss
Payload.......
```

### Large Message

The large message is optional.  The large message has a maximum value size of 16 MB.
 * First two bits must be set to:  `11`
 * Next 6 bits specify message type
 * 24 bits for message size

```
12345678 12345678 12345678 12345678
11tttttt ssssssss ssssssss ssssssss
Payload.......
```

### Huge Message

The huge message is optional.  The huge message has a maximum value size of 128 MB.
 * First two bits must be set to:  `10`
 * Next 3 bits specify message type
 * 27 bits for message size

```
12345678 12345678 12345678 12345678
10tttsss ssssssss ssssssss ssssssss
Payload.......
```


# Topology Requirements

## One-to-One

The comm channel MUST support one-to-one communication between components.

## Many-to-One

The comm channel MAY optionally support many-to-one communication between components.

## One-to-Many
The comm channel MAY optionally support one-to-many communication between components.


# Communication Modes

## Batch Mode

The comm channel MUST support a batch-oriented communication mode.  When a batch-oriented message is sent, the recipient MAY be notified at that time or later about the availability of the message(s) that have been written to the comm channel.

The comm channel SHOULD provide a notification of batch-oriented message availability to the recipient within some definable time limit.  The maximum time a batch-oriented message may sit prior to recipient notification SHOULD be a configurable option.

The batch-oriented comm mode is expected to have lower system "goodput" impact than the low-latency mode (if the low-latency mode is implemented).

## Low-Latency Mode

The comm channel SHOULD support a low-latency communication mode.  When a low-latency message is sent, the recipient SHOULD be notified immediately about the availability of the new message once the message payload is available for the recipient to read.

Note that low-latency messaging will decrease the total system "goodput" relative to other messaging models -- low-latency message receipt requires more context switching, all things being equal.

Note that low-latency messaging does not require a guaranteed maximum time to processing by the recipient.


# Message Ordering Requirements

The messages written to a one-to-one comm channel MUST be delivered in the order that they are written to the channel.  Note that this requirement implies that if a comm channel has one or more batch-mode messages written to it followed by a low-latency message, the recipient MUST receive the batch mode messages before the low-latency message.

Messages written to a many-to-one comm channel MAY be delivered in any order, so long as the messages from each writer are delivered in order.

Messages written to a one-to-many comm channel MAY be delivered in any order, so log as the messages to each recipient are delivered in order.

## Total Ordering Challenges In A Many-To-One Channel

The messages written to a many-to-one channel can be delivered in order only at the expense of coordination across the "many" channels.  This coordination may impose a significant performance impact on the applications using the comm channel.  Furthermore, a trade-off must be made between guaranteed delivery of each message and total ordering.  Those two guarantees are not simultaneously satisfiable.


# Blocking vs. Non-Blocking

## Writing

The comm channel SHOULD support the selection of blocking or non-blocking writes.  It would be optimal to support this at both channel creation time and on a per-write basis (to override the creation-time setting).

If the comm channel does not support the choice of blocking vs. non-blocking writes, it MUST support non-blocking writes that fail if the entire message can't fit in the available space in the channel.  The caller may opt to discard messages that cannot fit.  It may optionally support partial success of non-blocking writes.  If the comm channel supports partial success of non-blocking writes, it MUST also support partial success for non-blocking reads.

## Reading

The comm channel SHOULD support the selection of blocking or non-nonblocking reads.  It would be optimal to support this at both channel creation time and on a per-read basis (to override the creation-time setting).

If the comm channel does not support the choice of blocking vs. non-blocking reads, it MUST support non-blocking reads that fail if the entire message can't fit into the caller provided buffer.  It may optionally support partial success of non-blocking reads for messages that can not fit into the caller provided buffer.


# Performance Impact Requirements

The performance impact of the comm channel shall be assessed in terms of percentage reduction in the total system "goodput" over a fixed period of time.  The allowed goodput impact is a function of message mode, message size, and message frequency.  The table below contains candidate values for the allowed goodput impact limits.  The goodput will be assessed using the `ab` tool against an Apache server running on the monitored system.

NOTE:  The % Allowed Impact values are absolute guesses

|  Mode         |  Message Size in Bytes  |  Messages/Second  |  % Allowed Impact |
| ------------- | ----------------------: | ----------------: | ----------------- |
|  Batch        |  100                    |  100              | < 1
|  Batch        |  100                    |  1000             | < 1
|  Batch        |  100                    |  10000            | < 3
|  Batch        |  1024                   |  100              | < 1
|  Batch        |  1024                   |  1000             | < 1
|  Batch        |  1024                   |  10000            | < 5
|  Batch        |  4096                   |  100              | < 2
|  Batch        |  4096                   |  1000             | < 5
|  Batch        |  4096                   |  10000            | < 10
|               |                         |                   |
|  Low-Latency  | 100                     |  10               | < 1
|  Low-Latency  | 100                     |  100              | < 2
|  Low-Latency  | 100                     |  1000             | < 5
|  Low-Latency  | 1024                    |  10               | < 1
|  Low-Latency  | 1024                    |  100              | < 2
|  Low-Latency  | 1024                    |  1000             | < 5
|  Low-Latency  | 4096                    |  10               | < 2
|  Low-Latency  | 4096                    |  100              | < 5
|  Low-Latency  | 4096                    |  1000             | < 10

# Rendezvous Requirements

Associated with the comm channel, there must be some means for components that wish to communicate using the comm channel to find each other at runtime.

The rendezvous protocol/process should be implemented using administratively configurable component names.

See the [Rendezvous Protocol description](https://github.com/invincealabs/magicwand/wiki/Comms-Channel---Rendezvous-Protocol).



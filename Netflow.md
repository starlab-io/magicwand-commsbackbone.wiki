## Netflow
Communication channel and API to the mwcomms driver used to monitor protected application traffic (syscalls), send requests and receive responses. Requests can be used to query the driver for information or to specify and action to be taken.

### API
Communication uses a TCP/IP socket, the address and port are published by the mwcomms driver in XenStore on Dom0 
 at "/mw/pvm/netflow".

A python library used to interface with Netflow is located at:
magicwand-commsbackbone/util/mw_netflow.py

A python script used to exercise the netflow API is located at:
magicwand-commsbackbone/util/mw_netflow_consumer.py

The core netflow mwcomms driver files are located at:
magicwand-commsbackbone/exports/imports/mw_netflow_iface.h
magicwand-commsbackbone/common/message_types.h
magicwand-commsbackbone/protvm/kernel/mwcomms/mwcomms-netflow.h
magicwand-commsbackbone/protvm/kernel/mwcomms/mwcomms-netflow.c
magicwand-commsbackbone/protvm/kernel/mwcomms/mwcomms-socket.c

### Traffic Information
As soon as a Netflow connection is established with the mwcomms driver all protected application traffic monitoring data will be sent to the monitoring application in real time. Multiple connections can be established and traffic data will be sent to every connection client. Traffic is broken into chunks equivalent to syscalls:

* MtResponseSocketCreate
* MtResponseSocketShutdown
* MtResponseSocketClose
* MtResponseSocketConnect
* MtResponseSocketBind
* MtResponseSocketListen
* MtResponseSocketAccept
* MtResponseSocketSend
* MtResponseSocketRecv
* MtResponseSocketRecvFrom
* MtResponseSocketGetName
* MtResponseSocketGetPeer
* MtResponseSocketAttrib
* MtResponsePollsetQuery




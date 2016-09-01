This document describes the proposed Rendezvous Protocol to use in the comms channel.

NOTE:  This specification is incomplete.

# Key Assumption

> Xen's vchan mechanism will be used as the underlying communication mechanism of the comms channel.  If we choose to use some method other than vchan we will no doubt implement something that share its two main characteristics:  ring buffers of memory pages shared between domains using grant tables, and event channel based notification of readers and writers.

# Overview

XenStore is the "medium" used for the Rendezvous Protocol.  A base "path" for the Rendezvous Protocol is established and role/server/service specific Rendezvous Points are created under the base path by "Servers" to accept requests for new comm channel instances.  Clients wishing to establish a comm channel connection to a server create entries under the server-specific Rendezvous Point.  The Server responds by creating the requested comm channel and communicating its details to the Client through the use of an entry in XenStore.

## Example

| Path Role | Path
| --------- | -----
| Base path | `/magicwand/rp/`
| Telemetry Collector Rendezvous Point | `/magicwand/rp/telemetry/requests`
| Telemetry Client request  | `/magicwand/rp/telemetry/requests/<RANDOM-VALUE=1234>`
| Telemetry Collector response for request 1234 | `/magicwand/rp/telemetry/channels/1234/*`


# Components 

Components perform different roles in the Rendezvous Protocol.  The most obvious roles are "Client" and "Server".  There are two other supporting roles as well: the Rendezvous Protocol initiator and the Rendezvous Point creator.

These are the roles in the Rendezvous Protocol:
 * Rendezvous Protocol initiator
 * Rendezvous Point creator
 * Server (channel creator)
 * Client (channel requester)

## Rendezvous Protocol Initiator
The base path for the Rendezvous Protocol must be created from within dom0.  This is done by the Rendezvous Protocol Initiator.  The base path is world writable so that servers can create 

  The base path must be writable so that servers can create their own well-known Rendezvous Points "under" the Rendezvous Protocol's base path.

### Future Considerations

#### Security
There should be an additional layer involved that polices creation of paths under the Rendezvous Protocol's base path.  That can wait, it should have no impact on the Client behavior and no impact on the Client-facing Server behavior.

## Rendezvous Point Creator
Associated with each Server is a well known path in XenStore that serves as the Rendezvous Point for that Server.  The Rendezvous Point Creator creates this path and sets its permissions.

At least initially, it is quite likely that each Server will also act as its own Rendezvous Point Creator.

## Server:  Channel Creator
The "Server" in the Rendezvous Protocol is any component that will accept requests at a well-known path (the Rendezvous Point) to create new comm channel instances.  The Server may also create the Rendezvous Point path in XenStore that is used to accept these requests, but that is not the essential characteristic of a Server from the perspective of the Rendezvous Protocol.

## Client:  Channel Requester
The "Client" in the Rendezvous Protocol is any component that makes a request for a new comm channel.

## Mixed
A component may act as a Server and as a Client, so long as it does so for different Rendezvous Points.


# Operational Overview

This section describes the operation of the Rendezvous Protocol.

NOTE:  The current version of the Rendezvous Protocol does not provide for authentication or authorization.  Doing so should be possible without a significant material change in the behavior of the clients.

## Rendezvous Base Path Creation
The program in dom0 responsible for setting up the Rendezvous Protocol creates the base path for the Rendezvous Protocol and sets its permissions such that it is world writable.  It can do this using the`xenstore-write` and `zenstore-chmod` programs.  Below, the path "/magicwand/rp" in XenStore is created as the base path for the Rendezvous protocol.  The permission `b0` indicates that the path is owned by domain 0, and all domains have **b**oth read and write access to the path.
```
xenstore-write /magicwand/rp "Create Rendezvous Points under here"
xenstore-chmod /magicwand/rp b0
```

## Rendezvous Point Creation
The well-known Rendezvous Point for a Server is created by creating three paths under the base path.  The first path provides information about the Rendezvous Point.  The second is the path used by Clients to request a channel to the Server that is monitoring the Rendezvous Point for connection requests.  Creation or removal of the paths of a Rendezvous Point will occur within a XenStore transaction.  The third path is used to the hold responses from the Server for Clients.

In the example below, the Telemetry Collector creates a Rendezvous Point at "/magicwand/rp/telemetry".  The path "/magicwand/rp/telemetry/requests" is used to receive requests for comm channels from Clients.

The Rendezvous Point is created with domain 5 being the owner (the Telemetry Collector in our example) and with all other domains having read access.

```
xenstore-write /magicwand/rp/telemetry '{  \
    "serverName": "telemetryCollector",    \
    "serverDomain": 5                      \
    "credentials": "-- Eventually we'll care about authentication --" }'
xenstore-chmod /magicwand/rp/telemetry r5
```

The path for connection requests is also owned by domain 5, but any domain can write (but not read) it.
```
xenstore-write /magicwand/rp/telemetry/requests
xenstore-chmod  /magicwand/rp/telemetry/requests w5
```

The path for responses is also owned by domain 5, and other domains can not read or write it.
```
xenstore-write /magicwand/rp/telemetry/responses
xenstore-chmod /magicwand/rp/telemetry/responses n5
```

### Notes
The Rendezvous Point for a Server can be created from any domain.
If the service creates its own Rendezvous Point, it is simpler to get the ownership of the entry point set.

## Watching The Rendezvous Point

The Server the Rendezvous Point is for `WATCH`es the "requests" path so that it is notified by XenStore of new paths created under the Rendezvous Point.  Each new path represents a request for the creation of a new comm channel. Each request is uniquely identified by a random value chosen by the requesting Client.

## Requesting A New Comm Channel Instance

The Client requests a comm channel between it and a Server by writing a request message into the the Rendezvous Point for that server (the path that ends in "`/requests`").  The request message contains information about the client and the configuration of the requested comm channel.  The example below shows a Client in domain `43` requesting a comm channel from the Telemetry Collector from the previous examples.  The Client creates a random value to uniquely identify its request.  In this example, the random value is "TK421".
```
xenstore-write /magicwand/rp/telemetry/requests/TK421 '{    \
    "domain": 43,           \
    "toServerSize": 16384,  \
    "toClientSize": 4096,   \
    "credentials": "-- Eventually we'll care about authentication --" }'
xenstore-chmod /magicwand/rp/telemetry/requests/TK421 n43 b5
```

After the Client has created this entry, it begins polling XenStore for the path (in the "...`/responses/`" directory that the Server will create in response to the request.

## Receiving The Request

The Server is notified of the new entry in the monitored path and reads the request that the Client wrote into the requests directory.  After the Server processes the request, it will create an entry in the "`.../responses/`" directory for the Rendezvous Point indicating either that the request was rejected or indicating the path to the vchan that it created to satisfy the request.

If the request is rejected the Server creates an entry as show in the example (using the same random request ID as before).
```
xenstore-write /magicwand/rp/telemetry/responses/TK421 '{    \
    "status": "rejected",     \
    "domain": 5,              \
    "reason": "invalid credentials" }'
```

If the request is successful, the Server creates three entries as shown in the example below.  The first is the primary response path indicating the success.  The other two are created by `libxenvchan_server_init()`:  "ring-ref" for the grant table index for the vchan and "event-channel" that holds the notification event channel notification port number.
```
xenstore-write /magicwand/rp/telemetry/responses/TK421 '{    \
    "status": "success",      \
    "domain": 5 }'
... written by libxenvchan_server_init() ...
  /magicwand/rp/telemetry/responses/TK421/ring-ref
  /magicwand/rp/telemetry/responses/TK421/event-channel
```

## Delete Old Requests and Responses

The paths associated with requests and responses need to be deleted after the request has been rejected or when the allocated vchan is closed. 

# Security

As mentioned throughout this document, the Rendezvous Protocol has nearly no security protections against bad actors.  For now, that's probably fine.  I think we can probably modify the protocol so that the Server and Client perform some sort of bi-directional authentication.  Making sure they both sign a nonce with a key that has been signed by the same cert is probably the method that will introduce the least disruption to the protocol.  Ensuring that only Servers can create Rendezvous Points will require more substantial modifications to the Rendezvous Protocol.
***

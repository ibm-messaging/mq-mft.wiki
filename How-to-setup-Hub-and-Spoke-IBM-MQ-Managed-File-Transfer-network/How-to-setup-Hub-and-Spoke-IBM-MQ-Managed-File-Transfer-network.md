## Introduction

IBM MQ Managed File Transfer (MFT) transfers files between systems in a managed and auditable way, regardless of file size or the operating systems used. IBM MQ Managed File Transfer can be used to build a customized, scalable, and automated file transfer solution that is trusted and secure. Since IBM MQ Managed File Transfer runs on top of an existing IBM MQ network, it eliminates costly redundancies, lowers maintenance costs, and maximizes your existing IT investments. More details on IBM MQ Managed File Transfer is found [here](http://www.ibm.com/support/knowledgecenter/SSFKSJ_8.0.0/com.ibm.wmqfte.doc/wmqfte_intro.htm?cp=SSFKSJ_8.0.0%2F2&lang=en).

Agents are the key components of IBM MQ Managed File Transfer which transfer files from one point to another point over IBM MQ network.

The diagram below shows a simple IBM MQ Managed File Transfer topology. There are two agents, each connect to their own agent queue manager in an IBM MQ network. A file is transferred from the agent on the one side of the diagram, through the IBM MQ network, to the agent on the other side of the diagram. 
[[images/hub_spoke.png]]
Apart from agent queue managers, there are two other queue managers in the network, the coordination queue manager and a command queue manager. Applications and tools like MQExplorer connect to these queue managers to configure, administer, operate, and log IBM MQ Managed File Transfer activity in the IBM MQ network.

In a typical MFT setup, agents connect to their own queue manager, either in server bindings or client bindings mode. Due to security concerns/constraints, agents do not directly connect to the coordination queue manager. Agents are allowed connect to the coordination queue manager via their agent queue manager. The communication between agent queue managers and the coordination queue manager will often be trusted and secure. In fact the only time when agents directly connect to coordination queue manager if the coordination queue manager also happens to be one of the agent queue managers.

In this document we describe how to setup a Hub & Spoke style of IBM MFT network where the coordination queue manager acts as Hub and agent queue managers act as Spokes. The picture above describes the architecture of the setup.

The setup uses three machines with machine 1 hosting coordination queue manager while the other two machines host agent queue managers. All machines have installed MQ v8.0.0.2.

## Setup queue manager topolgy
In this setup there are three queue managers:

QMCORD - The coordination queue manager on machine 1

QMSRC  - Agent queue manager on machine 2

QMDEST - Agent queue manager on machine 3

The agent queue managers also act as command queue managers.

### Create queue managers

Run the commands below on machine 1 to create and start queue manager QMCORD.

`crtmqm QMCORD`

`strmqm QMCORD`

Run the commands below on machine 2 to create and start queue manager QMSRC.

`crtmqm QMSRC`

`strmqm QMSRC`

Run the commands below on machine 2 to create and start queue manager QMDEST.

`crtmqm QMDEST`

`strmqm QMDEST`

#### Configure QMCORD

On machine 1 run MQSC console. 

`runmqsc QMCORD`

Issue following commands in MQSC console

`DEF LISTENER (TCP_LISTENER) TRPTYPE(TCP) CONTROL(QMGR) PORT(1414)`

`START LISTENER(TCP_LISTENER)`

`DEF QL(XMITQ_QMSRC) USAGE(XMITQ)`

`DEF QL(XMITQ_QMDEST) USAGE(XMITQ)`

`DEF CHANNEL(QMCORD_TO_QMSRC) CHLTYPE(SDR) CONNAME('localhost(1415)') XMITQ(XMITQ_QMSRC) REPLACE`

`DEF CHANNEL(QMSRC_TO_QMCORD) CHLTYPE(RCVR) REPLACE`

`DEF CHANNEL(QMCORD_TO_QMDEST) CHLTYPE(SDR) CONNAME('localhost(1416)') XMITQ(XMITQ_QMDEST) REPLACE`

`DEF CHANNEL(QMDEST_TO_QMCORD) CHLTYPE(RCVR) REPLACE`

`END`

#### Configure QMSRC

On machine 2 start MQSC console

`runmqsc QMCSRC`

Issue the following commands in MQSC console

`DEF LISTENER (TCP_LISTENER) TRPTYPE(TCP) CONTROL(QMGR) PORT(1415)`

`START LISTENER(TCP_LISTENER)`

`DEF QL(QMCORD) USAGE(XMITQ)`

`DEF CHANNEL(QMSRC_TO_QMCORD) CHLTYPE(SDR) CONNAME('localhost(1414)') XMITQ(QMCORD) REPLACE`

`DEF CHANNEL(QMCORD_TO_QMSRC) CHLTYPE(RCVR) REPLACE`

`DEFINE QR(QMDEST) RQMNAME(QMDEST) XMITQ(QMCORD) REPLACE`

`END`

#### Configure QMDEST

On machine 3 start MQSC console

`runmqsc QMCDEST`

Issue the following commands in MQSC console

`DEF LISTENER (TCP_LISTENER) TRPTYPE(TCP) CONTROL(QMGR) PORT(1416)`

`START LISTENER(TCP_LISTENER)`

`DEF QL(QMCORD) USAGE(XMITQ)`

`DEF CHANNEL(QMDEST_TO_QMCORD) CHLTYPE(SDR) CONNAME('localhost(1414)') XMITQ(QMCORD) REPLACE`

`DEF CHANNEL(QMCORD_TO_QMDEST) CHLTYPE(RCVR) REPLACE`

`DEFINE QR(QMSRC) RQMNAME(QMSRC) XMITQ(QMCORD) REPLACE`

`END`

#### Start queue manager channels

After completing the queue managers, start the channels to establish connection between the queue managers.

On machine 1 start MQSC console again

`runmqsc QMCORD`

and issue the following commands

`START CHANNEL(QMCORD_TO_QMDEST)`

`START CHANNEL(QMCORD_TO_QMSRC)`

`END`

On machine 2 start MQSC console again

`runmqsc QMSRC`

and issue the following commands

START CHANNEL(QMSRC_TO_QMCORD)

`END`

On machine 3 start MQSC console again

`runmqsc QMDEST`

and issue the following commands

START CHANNEL(QMDEST_TO_QMCORD)

`END`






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




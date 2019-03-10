# Algorithm2 - MultiWire VertIO ##

This algorithm is meant to build off of a close simulation of virtIO which is what is currently implemented in Cisco's cloud computing. The algorithm itself mimics a single wire, but with multiple channels within it. Each channel corresponds to a number of input and output queues.

## void *run(void *argsv) ##

This method acts as a passer whos job is only job is to initialize arguments to be passed to the thread functions `movePackets`, spawn the thread, and wait for the thread to finish its work. The algorithm ensures that packets are written to output queues in the order they are grabbed from input queues. This is necessary to follow the problem constraint that flows stay in order and stay together in terms of a single flow cannot be spread out across multiple output queues.

Each worker thread has its own wire queue to manage and the number of worker threads is equal to `min(inputQueueCount, outputQueueCount)` (the minimum number queues on either side). We set it equal to the minimum so that each wire queue has at least 1 input and 1 output queue to manage.

## void assignQueues(int numQueuesToAssign[], int baseQueuesToAssign[], int passerQueueCount, int queueCountTracker) ##

The goal of this method is to partition input and output queues out to each wire queue (the middle man that passes queues from input to output) such that each wire has +- 1 input queue to manage and +- 1 output queue to manage compared to other wires. This allows an even as possible distribution among wires, as no input queue has "priority" over other input queues.

In order to tell a thread which queues it needs to manage, threadArgs struct containing members: 
* baseInputQueueNum - The base index in the array of input queues that the wire has to manage
* numInputQueuesAssigned - The number of input queues assigned; When added to the baseInputQueueNum it gets the last queue in the range of queues the wire needs to manage
* baseOutputQueueNum - The base index in the array of output queues that the wire has to manage
* numOutputQueuesAssigned - The number of output queues assigned; When added to the baseOutputQueueNum it gets the last queue in the range of queues the wire needs to manage
* coreNum - The core the worker thread should be assigned to
* queueNum - The queue number in reference to where the wire sits in the array of wire queues.

## void* movePackets(void* vargs) ##

This is the method the worker thread uses to switch control between grabbing packets from input queues and passing packets to output queues. It starts out by initializing variables then calling `alarm_start()` which signals for the 30 second timer to count down (defined in Global.md). While the timer is counting down, the method cycles in a while loop between `grabPackets()` and `passPackets()`. When the timer ends the thread finishes and returns, allowing the run function to return. 

## void multiGrabPackets(int toGrabCount, int baseInputQueueIndex, int numInputQueues, queue_t* mainQueue) ##

This method takes packets out of the input queues it was assigned to manage one at a time and writes them to its own queue. A set number of packets is grabbed from each input queue to allow fair shareing among input queues for space on the wire. If there not enough packets to grab at once from an input queue, the wire will move onto the next one. Once the wire fills up, then the method returns and `passPackets()` is called by `workerThread()`. When grabbing data out, the queue makes sure to grab the data first then set the position in the queue to free to ensure all data is out before the input queue writes over it. A `FENCE()` macro is used to tell the compiler not to reorder instructions that way we ensure the space is marked free after we write the data. `FENCE()` is defined in Global.md.

Upon grabbing a packet, the next spot to write to in the main wire is incremented and modded with the queue size as the queue is circular. The next spot to read from in the input queue is incremented and modded with the queue size as the queue is circular.

## void multiPassPackets(int baseOutputQueuesIndex, int numOutputQueues, queue_t* mainQueue) ##

This method takes packets out of the wire and distributes them to output queues it is assigned to manage based on their flow. It determines the output queue to send the packet data to by hashing its flow with the number of output queues there are. Once the wire runs out of packets, then the method returns and `grabPackets()` is called by `workerThread()`. When grabbing data out, the queue makes sure to grab the data first then set the position in the queue to free to ensure all data is out before something writes over it. A `FENCE()` macro is used to tell the compiler not to reorder instructions that way we ensure the space is marked free after we write the data. `FENCE()` is defined in Global.md.

Upon passing a packet, the next spot to read from in the main wire is incremented and modded with the queue size as the queue is circular. The next spot to write to in the input queue is incremented and modded with the queue size as the queue is circular.
# Global #

This file is for defining any functions that the framework may need. The associated header file contains the declaration of the functions and any global variables the framework may need. The macros are pretty self explanatory and you can refer to the comments above each set to determine where they are used.

## void set_thread_props(int tgt_core, long sched) ##

This function is called within a thread and sets its schedule to max priority and then assigns it to only run on a specific CPU (tgt_core). If the user passes 0 as the sched argument, then the schedule is not touched for the user. Otherwise the schedule is set to what the user defines. For maximum priority the schedule should be set to 2.

## Alarm: alarm_init() void alarm_start() void sig_alrm(int signo)  ##

This code relies initializes the thread to handle `SIG_ALRM` signals sent from the kernel and this is done by using the structure `struct sigaction` which is emptied and then only `SIG_ALRM` is added to the structure. The `sa_handler` for this structure is set to the function `sig_alarm()`, which only sets the global flag `endFlag` to *1 (TRUE)* when called and this indicates to the algorithm that movement of packets can begin.

The structure is then passed through the function `sigaction()` which changes the action of the process as specified by the `struct sigaction`.

## Packet Struct ##

This struct is used to represent a dumbed down packet, that still holds the important properties of a packet needed for testing. The members are defined as follows:

Members:
* length (size_t) - The total size of the payload of the packet
* flow (size_t) - The flow of the packet  
* order (size_t) - The order of the packet within its flow  
* data (unsigned char array) - Payload of the packet that will be filled with random data.

## Queue Struct ##

This struct is used to represent a circular queue data structure. The queue is a fixed size array that circles back to the beginning when it reaches the end. Various members within the queue are used to keep track of the next place to read and write to the queue.  

Members:
* toRead (size_t) - The next unread position in the queue  
* toWrite (size_t) - The next position to write to in the queue  
* count (size_t) - The number of packets read by the queue  
* data (packet_t array) - Space for packets in the queue  

## ThreadArgs Struct ##

This struct is used solely for passing arguments to the input and output threads and each member is define as follows:  

Members:
* queue (*queue_t) - pointer to the first queue for the thread to write to/process  
* threadNum (size_t) - The thread number relative to other threads in its set, used to index in shared queue array usually.
* coreNum (size_t) - used to define which core the processing queue should be assigned to  

## Input and Output Structs ##

These structs organize the data for the input and output queues and everything that would be needed to access them concurrently by itself and by other threads. We make an array of these so that each input and output thread gets its own.

Members:
* threadId (pthread_t) - The Id's for ech input/output thread
* threadArg (threadArgs_t) - Arguments to be passed to input/output threads
* queues (queue_t) - a built in queue, that the threads can use if they want
* bytecount (size_t) - the number of packets said output thread has processed
* readyFlag - flag that signals that the thread is ready
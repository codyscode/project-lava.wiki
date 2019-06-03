# Global #

This file is for defining any functions that the framework may need. The associated header file contains the declaration of the functions and any global variables the framework may need.

## void set_thread_props(int tgt_core) ##

This function is called within a thread and sets its schedule to max priority and then assigns it to only run on a specific CPU (tgt_core). 

## void assign_to_zero() ##

This function is similar to `set_thread_props()`, however it specifically assigns a thread to core 0 and doesn't mess with its scheduling.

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
* queueNum (size_t) - The queue number relative to other queues, used to index in queue array  
* coreNum (size_t) - used to define which core the processing queue should be assigned to  

## Input and Output Structs ##

These structs organize the data for the input and output queues and everything that would be needed to access them concurrently by itself and by other threads.

Members:
* queueCount (size_t) - The number of input/output queues
* threadIds (pthread_t) - The Id's for ech input/output thread
* threadArgs (threadArgs_t) - Arguments to be passed to input/output threads
* locks (pthread_mutex_t) - mutex locks for each input/output queue
* queues (queue_t) - an array queue structs
* finished (size_t) - flag that indicates when a given thread has generated x number of packets
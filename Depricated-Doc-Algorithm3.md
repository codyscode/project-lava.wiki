# Algorithm 3 - Test_Timer #

The purpose of this algorithm is meant to test the signals and timer functionality with the framework. These functions are meant to be used with other algorithms. As such for the purpose of testing, this algorithm only works on m input to m output queues or 1:1 ratio of input to output queues.

## void *run(void *argsv) ##
This is the main code and starts off checking if the if the specified run is 1:1, if it is then it continues; otherwise, whole process is terminated with an `exit(1)`.

Before the actual process of moving the packets between queues, we need to initialize our alarm by calling `alarm_init()`, there's a lot in this code so lets go a bit more in detail regarding this later on.

A thread is created for each transfer and since this algorithm is 1:1, then the number of threads created can be either the number of input queues of the number of output queues since they are the same value. I used the number of input queues which is globally defined by `input.queuecount`. The threads are created and the attributes are set, so that they do not inherit the schedule of the parent thread and this is done by calling

    Line 62: pthread_attr_setinheritsched(&attrs, PTHREAD_EXPLICIT_SCHED) 
  
where `attrs` is passed on when calling `pthread_create()` and the thread is create for the function `movePackets()`. There's is also `int *id`, declared in line 66, which is used to pass on the ID number for each thread. This ID number is used to set the thread properties for each thread and to define which core they should run on.

`set_thread_props(39)`, there are 40 cores available, with hyper threading enabled, in our testing server as such since we need to catch the signal, I sent it so that the main code for this algorithm is running on core 39 which is not being used by any of the other threads and to just wait and catch the signal, `SIG_ALRM` from the kernel once the timer expires.

After the last thread is created via `pthread_create()`, we need to wait for all of the threads to initialize and to *wait* before we actually start the alarm and start moving packets. This is done using the variable `int threadsWaiting`. Once all of the threads increment this variable, it'll equal the number of input threads and the following code `while(threadsWaiting < input.queueCount)`, in line 76, will become false and move and call `alarm_start()` which sets `startFlag` to *1 (TRUE)* and calls `alarm(RUNTIME)` which allows the thread to start moving packets and started the timer for `SIG_ALRM`.

### Line 37: alarm_init() ###
This code relies initializes the thread to handle `SIG_ALRM` signals sent from the kernel and this is done by using the structure `struct sigaction` which is emptied and then only `SIG_ALRM` is added to the structure. The `sa_handler` for this structure is set to the function `sig_alarm()`, which only sets the global flag `endFlag` to *1 (TRUE)* when called and this indicates to the algorithm that movement of packets can begin.

The structure is then passed through the function `sigaction()` which changes the action of the process as specified by the `struct sigaction`.

## static void *movePackets(void *args) ##
This is the function where all the threads are created for and is responsible for moving the packets from the input queues to the output queues.

The first thing to notice is that `set_thread_props()` is called and it set the thread to its own core using the argument `id` which was passed on to it earlier. We have `id + (output.queueCount + input.queueCount + 1)`, since there are cores allocated for each input and output queues and one is added for the next available core in order to offset the first `id` which is *0*.

The variable `threadsWaiting` is incremented and a mutex is used for this, so that multiple threads are not reading and writing to this variable at the same time. Then we have the loop `while(startFlag == 0)` which doesn't become false until all of the other threads are initialized and waiting at the same line in the code. Once all threads are waiting, the main code will set the `startFlag` to 1 when it calls `alarm_start()`. The packets are then moved constantly until `SIG_ALRM` is sent and the `endFlag` is set to 1. 

The algorithm works in a sequential order where the first packet to come in is also the first packet to go out, as it should. The read position for the input queue is only incremented when data is written to the output queue and the same applies for the output queue and its write position.

The order in which the packet is written to the output buffer is important, since the processing side of the framework is constantly polling when the `flow != 0` as such the packets payload and packet order must be written before the flow is changed. The `FENCE()` instruction is place in between the writing of the flow and the payload + packet order. This is because we want to use a compiler and memory barrier, so that the assembly instructions are not reordered.

Once the packet is written over to the output queue. The read and write counters are incremented and the flow of the packet in the input position is set to *0*, so that another packet can be written in that position by the input generating threads.

Since the processing and generating limits were taken, there should not be the case where there are missed packets, but just in case I keep track of any missed packets via the variable `missedPackets` and this is incremented when the output buffer does not have available space to write to. This is important since the number of packets passed is only kept track of if they are processed by the processing threads.

## NUMA nodes ##
There is some degradation of performance when we increase the number of input and output queues. This is because the packets are being transferred between separate NUMA nodes. Accessing memory that's on a different NUMA node is considered to be *remote memory* and there's a reduction of performance when compared to accessing *local memory* or memory within ones own NUMA node.

The issue with this is because of the way the framework is setup and which cores the input and processing threads are assigned to. The are assigned to the next available core and as such the input, processing, and packet moving threads are all assigned back to back and are spread across separate NUMA nodes. This is why the algorithm doesn't scale well when comparing 1to1 to 8to8 because theoretically 8to8 should be 8 times the packets moved by 1to1.

The framework will later need to be restructured to resolve this issue and the optimize respective algorithms.


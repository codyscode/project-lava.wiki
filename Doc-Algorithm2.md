# Algorithm 2 - Bitwise Patition

Before I discuss the how this algorithm works, I need to talk about the basic structure used for this algorithm. For this algorithm, there is a shared memory space use by the two sets of threads (since we're moving packets from M input threads to N output thread). The shared memory space contains packets queues; where, a packet queue is a general FIFO queue data structure that hold packets and the number of packet queues corresponds to the number of output threads, so if we have N output threads there will be N packet queues of some size, where the allocated size in this case is 1536, but we'll go more into detail on the size later on.


## pthread_t * run(void *argsv)

Now that we've discussed the general structure of the algorithm, we can go into the basic concept on how the algorithm work. Each packet queue in the shared memory space if partitioned based on the number of input threads, so for example *pktQueue[0]* which corresponds to the output packet queue for thread 0 will be partitioned between N input threads. The *run()* function is a separate thread which initializes the partition size to be used based on the number of input queues.

In order to prevent stale packets, the partitioning calculations is based on the number 1024 which is said to be the most optimal size in allowing packets to move quickly, but not allow packets to stay in the queue for too long where it may become stale. There is also the assumption that the packets themselves are cache aligned for a 64-byte alignment

The calculation is as follows, since were dealing with a 1024 packet block where each packet is already cache aligned; therefore, we just need to align each end of the partition to a 64 byte alignment. The 1024 byte block is partitioned between the number of input threads. First I check whether the partitioned blocks are already cache aligned *partision\_size = (1024/(input\_thread_count) % 64)*; otherwise, we have to pad the partitions for 64-byte alignment and this is done via *parition\_size = (1024/input\_thread_count) + (64 - ((1024/input\_thread_count) % 64))* and this all the initializing thread does.

## void *input_thread(void *args) ##
This is the generated input threads and this function assigned the input thread to its own core, calculates the bit mask based on the number of output threads, packets generation, and moves generated packets to the shared buffer space.

The core assignment is set via function *set\_thread\_props()* function and then calculates the bit mask where the mask can either be 1, 3, or 7 since the max number of output threads is 8. For example, a mask of 1 is needed for 2 output threads where it would mask the flow to the first bit and move the packet either to output thread 0 or 1 depending on the first bit of the flow.

A start flag is set when all other input threads set their *readyFlag* and this allows for initialization of the threads not to skew the results of our algorithms.

To the main portion of the is function is the algorithm portion. I won't go in depth into the packet generation since this is not the highlight of this documentation and the packet generation will be explained by the framework documentation. 

The algorithm is the flow in the shared buffer as a spin lock where a flow of 0 indicates that the position of the buffer is free and we can move the packet to that shared buffer based on flow and mask as described previously within is own partition of the shared buffer.

Partitioning out the output threads shared buffer between the input threads stop cache line from bouncing back and forth between the input threads, but each input thread can only write to within its own partition.

## void * output_thread(void * args) ##
Since the output thread holds the shared queue. It processes the entire queue sequentially. When an empty space is found in a partition it jumps to the next. If a packet is found, it is then memcpy'ed locally. That's the high level idea anyway. 


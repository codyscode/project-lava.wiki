# Algorithm 4

Algorithm 4 is meant to explore two main ideas: having a single set of intermediary shared queues and using a simple static assignment of input threads to output threads rather than parsing/hashing flows. The number of shared queues matches the number of input threads so input threads always know where to write. Merging happens on the output side. If there are more input threads than output threads some output threads will have to read from multiple queues.


## void *input_thread(void *args)

In the packet generation loop of each input thread, a random size packet is generated and it's flow and order are set (see documentation on packet generation). The thread then checks if there is currently data in the shared queue at the spot it's attempting to write to. If there is it waits until the output thread has consumed that data, it then writes the packet to that position and moves to the next index. When the index falls off the end of the buffer it wraps around to the beginning.

## void *output_thread(void *args)

Unlike input threads, output threads may be responsible for multiple shared queues. Each output thread starts on the first shared queue it's responsible for. If there is no data in that shared queue it immediately jumps to the next shared queue it's responsible for. The flow and order of the current packet are then verified.
If they are correct the packet is copied out of shared memory, otherwise an error is printed.



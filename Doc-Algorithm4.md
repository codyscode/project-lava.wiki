# Algorithm 4

Algorithm 4 is meant to explore two main ideas: having a single set of intermediary shared queues and using a simple static assignment of input threads to output threads rather than parsing/hashing flows. The number of shared queues matches the number of input threads so input threads always know where to write. Merging happens on the output side. If there are more input threads than output threads some output threads will have to read from multiple queues.


## void *input_thread(void *args)

Each input thread initializes it's own local buffer. The number of shared buffers (buffers in shared memory between input and output threads) matches the number of input threads and are the same size as the local buffers, so input threads always know where to write without parsing packet data. In the packet generation loop, a random size packet is generated and it's flow and order are set (see documentation on packet generation). This packet is written to the current address of ptr in the local buffer and ptr is incremented the length of the packet to the next address to write. When the local buffer becomes full, it waits until there is no data in the coresponding shared queue then copies the entire contents of the local buffer to the shared buffer and the local buffer is reset. While packets are being written to the local buffer, the thread has exclusive access to it so these writes stay in the cache. When the input thread finally memcpys to shared memory, it reads the data from it's own cache and writes it to shared memory, so local buffers are essentially never written back.  

## void *output_thread(void *args)

Each output thread initializes it's own local buffer. Output threads, unlike input threads, may be responsible for multiple shared queues. A static mapping of shared queues to output threads is generated, similar to modulus. The output thread starts on the first shared queue it's reponsible. It waits until there is a vector in shared memory to be read and then copies that vector to it's local buffer. This memcpys the vector into the output threads cache where all further processing takes place. The Vector is then parse from the beginning. Each time we read the packet we verify it's flow and order and read it's size. We then increment the read pointer to the begininning of the next packet based on the size of the packet we just read. 



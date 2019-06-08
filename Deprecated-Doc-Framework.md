# Framework #

The purpose of the framework is to act as a testbed for testing various algorithms in a controlled environment, while also not bottlenecking algorithms. The framework consists of a variable number (chosen by user) of input and output queues that help process packets. Input and output queues are assigned to their own thread and each thread is assigned to a core to avoid the cpu scheduler impacting performance.

## int main(int argc, char** argv) ##

The framework starts with error checking and making sure the correct number of arguments are passed on the command line. To run the algorithm, from the command line do: `sudo ./framework <input queue count> <output queue count>`. The framework supports anywhere from 1 to 8 input queues and 1 to 8 output queues. Sudo is required as we are repinning threads to certain cpus and this requires sudo access. 

Next, the framework assigns its main thread to core 0 on the cpu using `assign_to_zero()` which uses sudo access to repin the thread onto a cpu (more documentation can be found in global.md). The purpose of this is to ensure the main thread isnt randomly assigned to a core that an input or output thread is assigned to as the scheduling for input and output threads is set to max priority on a core , meaning the thread is never kicked off. By assigning the main thread to a specific core we ensure that it will always have cpu time to allow it to spawn all the threads it needs in a quick manner.

The framework then does error checking to ensure that the user entered a valid number of input and output queues.

Next, the framework initializes the thread attributes `attrs` to tell any thread with `attrs` that we want to set its schedule. The function `pthread_attr_setinheritsched(&attrs, PTHREAD_EXPLICIT_SCHED)` returns 0 if it succeeds. It then initializes the input and output queues by setting all positions in the queue to 0 and its initial read and write positions to 0.

For input queues, each queue gets its own thread and is managed by `void* input_thread(void *args)`. The arguments passed in are the core number the thread should be assigned to, the queue's number, and the associated queue struct. The thread is detached as it needs to continuously run even after an algorithm's thread returns to finish handling leftover packets. Detaching allows the thread to be properly freed upon termination of the framework.

For output queues, each queue gets its own thread and is managed by `void* processing_thread(void *args)`. The arguments passed in are the core number the thread should be assigned to, the queue's number,and the associated queue struct. If anything is passed out of order, the thread prints the error to the console then calls `exit(1)` to kill the process and indicate an error. The thread is detached as it needs to continuously run even after an algorithm's thread returns to finish handling leftover packets. Detaching allows the thread to be properly freed upon termination of the framework.

To manage the run function properly, the framework waits for all input queues to fill completely with data before calling `run()` which starts an algorithm. Upon `run()` returning the framework waits until all output queues have processed everything in their queues. The purpose of this is that we are counting the number of packets passed by an algorithm and the output queues maintain a counter each time they "process" a packet. 

Upon determining the count, the framework creates an output file that is a .csv format. The file is named after the name defined in the algorithm.c file using `getName()`. The line printed to an output file is 4 comma separated values: algorithm name, input queue count, output queue count, packets passed per second. The framework then prints out this same information to the console.

## void* input_thread(void *args) ##

This is the method that manages an input queue and generates packets to be fill the input queue. Each input queue generates a number defined number of separate flows equal to the global variable `FLOWS_PER_QUEUE`. The thread runs continuously and operates on a spin lock. Due to the spinlock the queue doesnt need to lock when it is also accessed (properly) by an another thread because when it writes a packet to its queue, it sets a flag (the flow member) to a non-zero value to indicate the packet is valid. When the queue fills up the input thread cycles in a while loop on the next spot to write until it becomes free. This ensures that data is accessed in FIFO order by whoever is accessing it, and allows concurrent access by the input thread and any other thread (in proper order).

The queue is a circular queue array, which means each data position is of fixed size, but the data being stored can be smaller than the fixed size. This leads to less efficient space use, but allows faster access within the array. The queue circles back to the beginning once it reaches the end.

To grab a packet properly from the input queue, the given thread should grab all data first, then set the flow to 0 to indicate all data has been grabbed and the spot is free to write over. The queue struct has a member that the algorithm can manipulate to manage where to read from next.

## void* processing_thread(void *args) ##

This is the method that manages an output queue and "processes" packets to ensure they are passed in order. According to the problem contraints each output queue is meant to process a certain flow and only that flow (the flow is determined by the algorithm). To account for this an expected array of all flows is initialized to 0 and is incremented upon seeing a packet of a given flow. The expected array works by indexing into it using the flow and comparing the order member to the expected member. If the expected is equal to the order in the packet, then the thread continuous processing normally. If an order is different from the expected, then it means a packet was passed out of order and an error message is printed to the console and `exit(1)` is called. When a packet is finished processing, the thread sets the flow to 0 to indicate the space is free to write to.

The queue is a circular queue array, which means each data position is of fixed size, but the data being stored can be smaller than the fixed size. This leads to less efficient space use, but allows faster access within the array. The queue circles back to the beginning once it reaches the end.

To pass a packet properly to the output queue, the given thread should fill all data first, then change the flow from 0 to indicate all data has been passed and the spot is ready to read. The queue struct has a member that the algorithm can manipulate to manage where to write to next.
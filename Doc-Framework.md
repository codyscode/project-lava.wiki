# Framework #

The purpose of the framework is to act as a testbed for testing various algorithms in a controlled environment, while also not bottlenecking algorithms. The framework consists of a standard interface for algorithms to define methods for and are linked upon compilation. The framework in a sense is a controlled testing environment that outputs results of the performance of algorithms ran in it.

## int main(int argc, char** argv) ##

The framework starts with error checking and making sure the correct number of arguments are passed on the command line. To run the algorithm, from the command line do: `sudo ./framework <input queue count> <output queue count>`. The framework supports anywhere from 1 to 8 input queues and 1 to 8 output queues. Sudo is required as we are repinning threads to certain cpus and this requires sudo access. The framework then does error checking to ensure that the user entered a valid number of input and output queues.

Next the framwork calls `check_if_ideal_conditions()` to ensure that the testing environment is as controlled as possible. We do this second as this is the most important piece that defines if we should even setup the test or not.

Next, the framework assigns its main thread to core 0 on the cpu using `assign_to_zero()` which uses sudo access to repin the thread onto a cpu (more documentation can be found in global.md). The purpose of this is to ensure the main thread isnt randomly assigned to a core that an input or output thread is assigned to as the scheduling for input and output threads is set to max priority on a core , meaning the thread is never kicked off. By assigning the main thread to a specific core we ensure that it will always have cpu time to allow it to spawn all the threads it needs in a quick manner.

The flags for the barriers for the threads is put up (startFlag set to 0). This flag controls when all the threads should start their work. Additionally the flag signaling to stop is unset (endFlag set to 0).

Next, the framework initializes the thread attributes `attrs` to tell any thread with `attrs` that we want to set its schedule. The function `pthread_attr_setinheritsched(&attrs, PTHREAD_EXPLICIT_SCHED)` returns 0 if it succeeds. It then initializes the input and output queues by setting all positions in the queue to 0 and its initial read and write positions to 0.

After everything is setup, the framework calls the users run function to setup anything that they need for their algorithm. Whatever they need, whether it be extra helper threads, or initializing queues, should be defined in the users `pthread * run()` function. 

The next thing to is spawn the user threads and we do this by calling the `spawn_input_threads()` and `spawn_output_threads()` to spawn all the threads. Each thread should signal when they are ready to pass packets by setting the appropriate flag.

Once the threads have signaled they are ready and error checking is done using `check_threads()` method (ensures that no thread started early and all threads have signaled they are ready). The framework drops the barrier by setting the startFlag to 1 and starting the alarm function (defined in global).

While the counter is counting down, the framework takes samples of total bits passed and outputs this estimate to this user during this time. It additionally prints out the remaining time. All of this is done in the `monitor_threads()` method.

Upon termination, the alarm function signals an interrupt and kills all threads using `pthread_cleanup()`. It additionally calculated the total bits passed in the time and then divides it by the time to get the bits per second passed.

Finally, the framework creates an output file that is a .csv format. The file is named after the name defined in the algorithm.c file using `getName()`. The line printed to an output file is 4 comma separated values: algorithm name, input queue count, output queue count, average bits passed per second. The framework then prints out this same information to the console.

## void check_if_ideal_conditions() ##

This is an error checking method to ensure that the number of processes running on the system is consistent across testing various algorithms. It does so by executing "ps-au" using the `system()` command and piping the output into a temp file. The temp file is then parsed and ignores lines that contain any of the strings in the toIgnore array. If a process is discovered that does not contain a substring in the toIgnore array, the user is prompted whether they want to continue the test or not. Before completion of the method, the temp file is closed then deleted from the system.

## void init_built_in_queues() ##
Because the framework comes with built-in queues that users can use in their algorithms, these queues need to be reset each time as C doesnt do this for you automatically. So this method just inintializes everything to its base vale and then returns.

## void spawn_input_threads(pthread_attr_t attrs, function input_thread) ##

This is a method that grabs the method defined in algorithm.c for what an input thread should do with the packets its outputing. If the user doesnt define this method the framework exits and error message is printed. After grabbing the method from the algorithm.c file, the framework spawns M input threads, defined by the user on the command line. An argument struct is created to pass a base core and the relative index of said thread in the set of input threads.

## void spawn_output_threads(pthread_attr_t attrs, function processing_thread) ##

This is a method that grabs the method defined in algorithm.c for what an output thread should do with the packets its recieving. If the user doesnt define this method the framework exits and error message is printed. After grabbing the method from the algorithm.c file, the framework spawns N output threads, defined by the user on the command line. An argument struct is created to pass a base core and the relative index of said thread in the set of output threads.

## void check_threads() ##

The purpose of this method is to ensure that no thread has started before it shouldve to keep results consistent and to ensure that the user has created their algorithm to set the appropriate flags properly. It does so by checking the count of packets passed (this count is used at the end to determine the results of the algorithm). If a thread is found to be working before it should the framework outputs this information and the testing is stopped.

## void monitor_threads() ##

The purpose of this method is to output to the user an estimation of how their algorithm is performing. It doesnt impact the performance of the system as the main framework thread is pinned to core 0 and other threads are pinned to other cores. It does so by spinning through a while loop until time is up and every 2 seconds it updates the estimated bits per second and every second it updates the time remaining.

## void output_data() ##

Once the data has been computed it is read by this method and the results are formatted to a csv file. If the csv file for the algorithm exists already, the results are appended to it. Otherwise the file is created then the results are written to it. The data is outputed in a csv format with the following columns: algorithm, input, output, bits. The first defines the algorithm name, the second defines the number of input threads, the third defines the number of output threads, and the last defines the average bits per second.


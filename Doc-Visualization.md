# Visualization Python Script #

The purpose of this script is to tangibly see the results of the runs of the framework code with various Algorithms. The python script parses through CSV data files that the framework will create to make scatter plots or Bar graphs to represent the data points in an easier manner. The “.csv” files will have the format:

Algorithm,Input,Output,Bits\
Algorithm1,1,1,37667

Algorithm states the algorithm used for the run.
Input, specifies the number of input threads
Output, specifies the number of output threads
Bits, specifies the number of bits processed in 15 seconds between the Input and Output threads.

Each CSV file will contain 64 datapoints of 1x1 – 8x8 input to output threads for one Algorithm, marked by a timestamp in the name of the CSV file.

Types of graphs created:
1. Point Plot, shows all 64 runs of an indivudual algorithm for a given timestamp color coded based on Input to Output case.
2. Final_Comparison graph, this creats a bar plot that averages out all 64 iterations from multiple runs to see the average performance of each algorithm.
3. Poster Plot, This case 3 performance scenarios for all the algorithms, this visual was primarily created to be displayed on out poster.
4. Bar graph, this creates a chart based on all the CSV file runs, which allows us to see a visual comparison between multiple algorithms, and with multiple repetitive runs we would be able to obtain a graph with averaged data points for different input to ouput thread scenarios.

## How to Run Script ##

To run the python script all that need to be done is type: 
“python visualization.py <Directory>”
We need to specify the folder that contains all the CSV data files that need to be analyzed. The script looks through and plots the data into a “Plots” sub directory in the local working directory.




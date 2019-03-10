# Visualization Python Script #

The purpose of this script is to tangibly see the results of the runs of the framework code with various Algorithms. The python script parses through CSV data files that the framework will create to make scatter plots or Bar graphs to represent the data points in an easier manner. The “.csv” files will have the format:

Algorithm,Input,Output,Packet
singleWire,1,1,37667

Algorithm states the algorithm used for the run.
Input, specifies the number of input queues
Output, specifies the number of output queues
Packet, specifies the number of packets processed in 1 second between the Input and Output queues.

Each CSV file will contain 64 datapoints of 1x1 – 8x8 input to output queues for one Algorithm, marked by a timestamp in the name of the CSV file.

Two types of graphs will be created:
1) Cat plot for one individual CSV file with displays 64 datapoints for one Algorithm, this allows us to see trends within 1 type of algorithm, looks similar to a scatter plot
2) Bar graph, this creates a chart based on all the CSV file runs, which allows us to see a visual comparison between multiple algorithms, and with multiple repetitive runs we would be able to obtain a graph with averaged data points.

## How to Run Script ##

To run the python script all that need to be done is type: 
“python visualization.py <Directory>”
We need to specify the folder that contains all the CSV data files that need to be analyzed. The script looks through and plots the data into a “Plots” sub directory in the local working directory.




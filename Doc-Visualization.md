# Visualization Python Script #

The purpose of this script is to tangibly see the results of the runs of the framework code with various Algorithms. The python script parses through CSV data files that the framework will create to make scatter plots or Bar graphs to represent the data points in an easier manner. The “.csv” files will have the format:

Algorithm,Input,Output,Bits\
Algorithm1,1,1,37667

Algorithm states the algorithm used for the run.
Input, specifies the number of input threads
Output, specifies the number of output threads
Bits, specifies the number of bits processed in 15 seconds between the Input and Output threads.

Each CSV file will contain 64 data points of 1x1 – 8x8 input to output threads for one Algorithm, marked by a timestamp in the name of the CSV file.

Types of graphs created:
1. Point Plot, shows all 64 runs of an individual algorithm for a given timestamp color coded based on Input to Output case. This helps show how efficiently an algorithm deals with equal amount of queues, input greater than output queues, and input less than output queues. 
2. Final_Comparison graph, this creates a bar plot that averages out all 64 iterations from multiple runs to see the average performance of each algorithm. This graph displays which algorithm, on average, performed the best.
3. Poster Plot, This case 3 performance scenarios for all the algorithms, this visual was primarily created to be displayed on out poster.
4. Bar graph, this creates a chart based on all the CSV file runs, which allows us to see a visual comparison between multiple algorithms, and with multiple repetitive runs we would be able to obtain a graph with averaged data points for different input to output thread scenarios.

## Why Python? ##

The Python coding language was chosen because it was easy to learn and understand compared to other languages with plotting capabilities. The pandas and seaborn libraries also played a big part in choosing python at they had their own plotting functions. This allowed the learning curve to be much shorter and more time focusing on playing with the plots create the desired results.

## How the Script is Structured ##
checkDirectory(); - deals with grabbing the data in the CSV file runs and analyzing it. 

The next few functions are the ones that plot. These functions create plots with a set x and y axis usually being bits and input or output queues depending on the type of plot function set. They then create the plots and move the plot images to the "Plots" directory. 

catSubPlot(); - creates a cat plot with the input queues as the x axis and the y axis as gigabits per second.The output queues are the ones being plotted
barSubPlot(); - creates a bar plot with the output queues as the x axis and the gigabits as the y axis. Each algorithm gets plotted
posterPlot(); - creates a bar plot with the average gigabits per second of each algorithm
lineSubPlot(); - creates a line plot for an algorithm and for input and output queues 1-8.  

The last few functions run the plot functions with data inputted from the checkDirectory(); function. 
runCat(); - runs the data through the catSubPlot function
runLine(); - runs the data through the lineSubPlot function
singleRun(); - runs a line plot for one run of data
collectionRun(); - runs a line plot for runs 1-1 to 8-8 
posterRun(); - creates a bar graph for each run of 4-8, 8-4, and 8-8 for each algorithm
algorithmComparison(); - compares the averages of each algorithm 
efficientRun(); - finds the algorithm with the highest gigabits per second on average




## How to Run the Script ##

To run the python script all that need to be done is type: 
“python visualization.py <Directory>”
We need to specify the folder that contains all the CSV data files that need to be analyzed. The script looks through and plots the data into a “Plots” sub directory in the local working directory. The 





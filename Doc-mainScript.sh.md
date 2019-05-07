# mainScript.sh #
This script is meant to be a single point of entry for automating common tasks in the project. It takes flags as arguments that specify which tasks to carry out and executes them in that order.

## Flags: ##

   1. go to upper level directory in repo and call ./mainScript.h [args]  
    2. [args]:  
  <ul>  <li>   -h 	     Print help</li>
      <ul><li>        - This command will bring up this list.</li></ul>
	<li>    -t	     Run tests on all algorithms</li>
      <ul><li>          - This will automatically make and build all algorithms.c files in Algorithm*/ folders in the same folder as the mainScript.sh</li></ul>
	<li>    -q       runs quick test on all algorithms</li>
      <ul><li>          - This will automatically make and build all algorithms.c files in Algorithm*/ folders in the same folder as the mainScript.sh but only the M = 1 N = 1 iteration</li></ul>
	<li>    -w	     Push benchmark results to wiki</li>
      <ul><li>          - Pushes the results to the project-lava.wiki repo which should exist along side the project-lava repo</li></ul>
	<li>    -v       Turns CSV files into visualizations</li>
      <ul><li>          - Should be done after a successful test run, do not use with -r   </li></ul>           
	<li>    -s  "al_name"    Will run test on a specific algorithm only</li>
      <ul><li>          - A search will be done in all the Algorithm*/ folders for an algorithm.c file with the name Defined in it.</li></ul>
    <li>    -r		 Will run all test on all algorithms 10 times and run visualizations each time</li>
      <ul><li>          - This test runs -t version 10 times, it also takes care of moving files to the project-lava.wiki and calling the visualization script.</li></ul>
 </ul>



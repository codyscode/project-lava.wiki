# mainScript.sh #
This script is meant to be a single point of entry for automating common tasks in the project. It takes flags as arguments that specify which tasks to carry out and executes them in that order.

## Flags: ##

**-h** &nbsp;&nbsp;&nbsp;&nbsp; Displays currently available options

**-t** &nbsp;&nbsp;&nbsp;&nbsp; Tests all algorithms: makes each algorithm in TestEnvironment (denoted by folder names TestEnvironment/Algorithm*), calls testScript.sh, then runs make clean. This is called by Travis to run build tests but can also be used to manually test. NOTE: Running this option will cause the result.csv files to be dumped into the same directory as mainScript.sh so it often makes sense to follow it with the -w flag which will move those .csv files to the wiki where they belong.

**-q** &nbsp;&nbsp;&nbsp;&nbsp; quick test that only runs the 4:4 iteration of each algorithm. Used developer for testing.

**-w** &nbsp;&nbsp;&nbsp;&nbsp;  Moves result.csv files into the wiki folder and pushes them to the wiki.



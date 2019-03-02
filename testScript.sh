#! /bin/bash
#Set -e should stop the runs if any of the framework runs error out. 
#The framework will be doing the writing out.
#After the run this needs to push to git Wiki.
#current usage format will be testscript.sh -w <filename>
#set -e

for ((i=1; $i < 9; i++)) ; do
	for((j=1; $j < 9; j++)) ; do
		./TestingEnvironment/Framework/framework $i $j
	done
done

if [ $1 == 'w' ]
then
	cd ..
	cd project-lava.wiki
	git pull
	cp ~/project-lava/$2 ~/project-lava.wiki/
	git add $2
	git commit -m "Adding run to the Database"
	git push
fi

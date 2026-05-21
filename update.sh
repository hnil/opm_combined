git checkout master
git remote update
git merge origin/master
git subtree pull --prefix=opm-common opm-common master --squash
git subtree pull --prefix=opm-grid opm-grid master --squash
git subtree pull --prefix=opm-simulators opm-simulators master --squash
git push origin HEAD

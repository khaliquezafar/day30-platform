# Platform of Northwind Books
Cluster: 4.22.22, one node (lab)
## Daily work
- New team: ./new-team.sh NAME, then a pull request
- New image: ./build.sh, then change the digest in apps/books/kustomization.yaml
- Undo a release: git revert
## Emergency
- Lost project: pause the ApplicationSet, restore with OADP, activate it again
- Measured recovery time: (write your number here)
## Known weaknesses
- One node, one replica of the database, backup on the host of the cluster

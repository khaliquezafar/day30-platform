#!/bin/bash
t() { if eval "$2" > /dev/null 2>&1; then echo "OK      $1"; else echo "FAILED  $1"; fi; }
K=../bruno.kubeconfig
t "1 team has its projects"    '[ $(oc get ns -l team=books --no-headers | wc -l) = 2 ]'
G="oc get application -n openshift-gitops --no-headers"
t "2 Git and cluster agree"    '! $G | grep -v Synced'
t "2 team can't change prod"   '! KUBECONFIG=$K oc auth can-i patch deployments -n books'
R="oc get deployment web -n books -o jsonpath={.status.readyReplicas}"
t "3 two pods are ready"       '[ $($R) = 2 ]'
t "4 backup is planned"        'oc get schedule.velero.io books -n openshift-adp | grep Enabled'
t "5 a restore was completed"  'oc get restore.velero.io after-disaster -n openshift-adp'
t "6 quota and network rules"  'oc get quota/team networkpolicy/default-rules -n books'
t "7 no Secret in Git"         '! grep -rqE "^kind: Secret$" apps teams platform'
t "8 alert rule is loaded"     'oc get prometheusrule shop -n books'
t "  kubeadmin is removed"     '! oc get secret kubeadmin -n kube-system'
O="oc get clusteroperators --no-headers"
t "  all Operators are fine"   '! $O | grep -vE "True +False +False"'
t "  shop answers"             'curl -skf https://shop.$APPS'

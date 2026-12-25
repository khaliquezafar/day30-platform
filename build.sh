#!/bin/bash
# starts the pipeline and prints the digest of the new image
RUN=$(oc create -n books-build -o name -f - <<YAML
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata: {generateName: shop-}
spec:
  pipelineRef: {name: shop}
  params: [{name: url, value: $REPO}]
  workspaces:
    - name: shared
      volumeClaimTemplate:
        spec: {accessModes: [ReadWriteOnce], resources: {requests: {storage: 1Gi}}}
YAML
)
until [ "$S" = True ] || [ "$S" = False ]; do sleep 5
  S=$(oc get -n books-build $RUN -o jsonpath='{.status.conditions[0].status}'); done
[ $S = True ] || { echo "The build has failed: $RUN" >&2; exit 1; }
oc get -n books-build $RUN -o jsonpath='{.status.results[0].value}{"\n"}'

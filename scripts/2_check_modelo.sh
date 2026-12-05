az ml model list -g rg-mlops-miguel -w mlw-mlops-miguel -o table

az ml model show -n sentimiento-local -v 1 -g rg-mlops-miguel -w mlw-mlops-miguel \
  --query "{nombre:name, version:version, etiquetas:tags}" -o json
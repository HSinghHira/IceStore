---
site: https://jena.apache.org/documentation/fuseki2/
source: https://github.com/SemanticComputing/fuseki-docker
keywords: [fuseki, apache jena, sparql, rdf, triple store, knowledge graph]
variables:
  - name: ENABLE_DATA_WRITE
    group: Dataset
    default: "false"
    description: >-
      Allow writes through the Graph Store protocol.
  - name: ENABLE_SHACL
    group: Dataset
    default: "false"
    description: >-
      Turn on SHACL validation.
  - name: QUERY_TIMEOUT
    group: Dataset
    default: "60000"
    description: >-
      Query timeout in milliseconds.
---

# Apache Jena Fuseki

Apache Jena Fuseki is a SPARQL 1.1 server. Load RDF data into its TDB store and query or update it over HTTP, or in the web page. This image, from the University of Helsinki's SeCo group, has a ready dataset, ds, with a full-text index.

## Features

- SPARQL 1.1 query and update
- TDB storage with a text index
- Graph Store protocol
- Web page for queries and uploads
- SHACL validation

## How to use

1. Open the app's logs and find the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8350 and sign in as admin.
3. Query the ds dataset at http://[ZIMAOS-IP-ADDRESS]:8350/ds/sparql.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the admin password. Then open http://[ZIMAOS-IP-ADDRESS]:8350.

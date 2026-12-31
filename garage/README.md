# Garage S3 Storage

Garage is a distributed object storage system written in Rust that implements the S3 API.

Garage uses a decentralized architecture where nodes participate in the distributed storage system. This makes it
particularly interesting for deployments where you might have several relatively small nodes spread across different
locations instead of one large storage cluster.

For example, you could have infrastructure distributed across several sites:

```mermaid
flowchart LR
    subgraph SiteA ["Site A (Primary DC)"]
        direction TB
        N1["Node 1"] --- N2["Node 2"] --- N3["Node 3"]
    end

    subgraph SiteB ["Site B (Secondary / Edge)"]
        direction TB
        N4["Node 4"] --- N5["Node 5"] --- N6["Node 6"]
    end

    SiteA <-->|" Geo-distributed sync / WAN "| SiteB

```

This is one of the areas where Garage differs significantly from the traditional MinIO mental model.
# Overview

OpenZiti can report system metrics in a few different ways:

- Scraping metrics using the [Prometheus](https://www.prometheus.io/) format
- Writing to a file
- On-demand report

No metrics are reported by default.

## Prometheus endpoint

The network controller can expose a `/metrics` endpoint that returns metrics for the whole network in the Prometheus
format. See [Prometheus endpoint](./40-prometheus.md) for more information.

## File reporter

The network controller can write metrics to a text file at a configurable rate. The controller writes metrics for the
whole network. See [File reporter](./20-file.mdx) for more information.

## On demand

The inspect facility built into the Ziti Fabric CLI can retrieve metrics from some or all network components on
demand. The metrics can be displayed in plain text or JSON format. See [On demand](./30-inspect.md) for more
information.

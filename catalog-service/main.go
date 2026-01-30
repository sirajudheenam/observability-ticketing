package main

import (
	"net/http"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promhttp"
)

var requests = prometheus.NewCounter(
	prometheus.CounterOpts{
		Name: "catalog_requests_total",
		Help: "Total catalog requests",
	},
)

func main() {
	prometheus.MustRegister(requests)

	http.HandleFunc("/products", func(w http.ResponseWriter, r *http.Request) {
		requests.Inc()
		w.Write([]byte("[{\"id\":1,\"name\":\"Ticket A\"}]"))
	})

	http.Handle("/metrics", promhttp.Handler())

	http.ListenAndServe(":8080", nil)
}

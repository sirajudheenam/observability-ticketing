package main

import (
	"net/http"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promhttp"
)

var adds = prometheus.NewCounter(
	prometheus.CounterOpts{
		Name: "basket_add_total",
		Help: "Items added to basket",
	},
)

func main() {
	prometheus.MustRegister(adds)

	http.HandleFunc("/add", func(w http.ResponseWriter, r *http.Request) {
		adds.Inc()
		w.Write([]byte("Dude !! Item added\n"))
	})

	http.Handle("/metrics", promhttp.Handler())

	http.ListenAndServe(":8080", nil)
}

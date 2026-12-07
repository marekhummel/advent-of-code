package main

import (
	"aoc/src/2026/golang/solutions/day07"
	lib "aoc/src/lib/golang"
	// aoc:imports
)

func main() {
	lib.Run(2026, map[int]lib.Solution{
		7: lib.NewSolution(day07.Part1, day07.Part2),
		// aoc:solutions
	})
}

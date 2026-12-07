package day07

import (
	lib "aoc/src/lib/golang"
	"sync"
)

type Position struct {
	x, y int
}

type Instruction struct {
	output    string
	operation string
	args      []string
	position  Position
}

func (inst Instruction) Compute(broker *lib.Broker[Position], ready *sync.WaitGroup, done <-chan struct{}) {
	values, ok := inst.getArgs(broker, ready, done)
	if !ok {
		return
	}

	result := inst.position
	switch inst.operation {
	case "RELATIVE":
		reference := values[inst.args[0]]
		result = Position{reference.x + inst.position.x, reference.y + inst.position.y}
	case "BETWEEN":
		first, second := values[inst.args[0]], values[inst.args[1]]
		result = Position{(first.x + second.x) / 2, (first.y + second.y) / 2}
	}
	broker.Publish(inst.output, result)
}

func (inst Instruction) getArgs(broker *lib.Broker[Position], ready *sync.WaitGroup, done <-chan struct{}) (map[string]Position, bool) {
	valChs := make(map[string]chan Position)
	for _, arg := range inst.args {
		if _, ok := valChs[arg]; !ok {
			valChs[arg] = broker.Subscribe(arg)
		}
	}

	// All subscriptions must be ready before any instruction publishes
	ready.Done()
	ready.Wait()

	values := make(map[string]Position)
	for arg, valCh := range valChs {
		select {
		case values[arg] = <-valCh:
			broker.Unsubscribe(valCh)
		case <-done:
			return nil, false
		}
	}
	return values, true
}

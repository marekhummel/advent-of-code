package day07

import (
	lib "aoc/src/lib/golang"
	"fmt"
	"strings"
	"sync"
)

func parseInput(input []string) ([]Instruction, error) {
	instructions := make([]Instruction, 0, len(input))
	for _, line := range input {
		instruction, err := parseLine(line)
		if err != nil {
			return nil, err
		}
		instructions = append(instructions, instruction)
	}
	return instructions, nil
}

func parseLine(line string) (Instruction, error) {
	fields := strings.Fields(line)
	if len(fields) < 4 || fields[1] != "is" {
		return Instruction{}, fmt.Errorf("invalid instruction: %s", line)
	}

	inst := Instruction{output: fields[0]}
	coordinates := fields[2]
	switch {
	case len(fields) == 4 && fields[2] == "at":
		inst.operation = "DIRECT"
		coordinates = fields[3]
	case len(fields) == 5 && fields[3] == "from":
		inst.operation = "RELATIVE"
		inst.args = []string{fields[4]}
	case len(fields) == 6 && fields[2] == "between" && fields[4] == "and":
		inst.operation = "BETWEEN"
		inst.args = []string{fields[3], fields[5]}
		return inst, nil
	default:
		return Instruction{}, fmt.Errorf("invalid instruction: %s", line)
	}

	_, err := fmt.Sscanf(coordinates, "%d,%d", &inst.position.x, &inst.position.y)
	return inst, err
}

func compute(instructions []Instruction, broker *lib.Broker[Position], done <-chan struct{}) *sync.WaitGroup {
	ready := new(sync.WaitGroup)
	ready.Add(len(instructions))
	workers := new(sync.WaitGroup)
	workers.Add(len(instructions))
	for _, inst := range instructions {
		go func() {
			defer workers.Done()
			inst.Compute(broker, ready, done)
		}()
	}
	return workers
}

func locate(instructions []Instruction, target string) Position {
	broker := lib.NewBroker[Position]()
	go broker.Start()

	resultCh := broker.Subscribe(target)
	done := make(chan struct{})
	workers := compute(instructions, broker, done)
	defer func() {
		close(done)
		workers.Wait()
		broker.Stop()
	}()
	return <-resultCh
}

func Part1(input []string, _ bool) (lib.Result, error) {
	instructions, err := parseInput(input)
	if err != nil {
		return lib.Unsolved, err
	}
	position := locate(instructions, "SHOVEL")
	return lib.Text(fmt.Sprintf("%d,%d", position.x, position.y)), nil
}

func Part2(_ []string, _ bool) (lib.Result, error) {
	return lib.Unsolved, nil
}


# Experiment Run Log

This log outlines the architectural iterations explored to achieve sub-100ms playout delays on Profile B while keeping deadline misses under 1.00% and bandwidth overhead under 2.00x.

## Summary Table

| Profile   | Delay (ms) | Miss % | Overhead | Strategy / Modifications                          | Result  |
| :-------- | :--------- | :----- | :------- | :------------------------------------------------ | :------ |
| Profile B | 90 ms      | 1.00%+ | >2.00x   | Initial naive Block FEC / Sliding Window          | INVALID |
| Profile B | 60 ms      | 16.80% | 1.95x    | 1-Frame Time-Interleaved Redundancy (20ms gap)    | INVALID |
| Profile B | 80 ms      | 1.80%  | 1.95x    | 1-Frame Time-Interleaved Redundancy (20ms gap)    | INVALID |
| Profile B | 85 ms      | 0.87%  | 1.95x    | Proactive Immediate Redundancy (9/10 Duty Cycle)  | VALID   |
| Profile B | 82 ms      | 0.87%  | 1.95x    | Proactive Immediate Redundancy (9/10 Duty Cycle)  | VALID   |
| Profile B | 80 ms      | 1.40%  | 1.95x    | Proactive Immediate Redundancy (9/10 Duty Cycle)  | INVALID |
| Profile B | 80 ms      | 1.33%  | 1.98x    | Maximized Proactive Redundancy (14/15 Duty Cycle) | INVALID |
| Profile B | 81 ms      | 0.80%  | 1.98x    | Maximized Proactive Redundancy (14/15 Duty Cycle) | VALID   |

## Detailed Iterations

### 1. 1-Frame Time Interleaving (60ms & 80ms)

* **Change**: Staggered the duplicate packet transmission by exactly 20ms, pairing it alongside the next sequential primary frame.
* **Why**: Attempted to defeat correlated burst losses by introducing time diversity.
* **Observation**: Failed heavily at low delays. The artificial 20ms hold-back penalty at the sender caused recovered packets to cross the network wire too late, routinely missing the tight playout clocks.

### 2. Immediate Budget Replication - 9/10 Cycle (85ms & 82ms)

* **Change**: Swapped to immediate back-to-back packet duplication. Dropped 1 out of every 10 duplicates (`seq % 10 != 0`) to enforce a 1.95x bandwidth overhead cap.
* **Why**: Eliminated the 20ms interleaving wait penalty, allowing backup packets the maximum possible time to traverse the wire.
* **Observation**: Successfully achieved the first legitimate valid benchmarks at 85ms and 82ms (0.87% miss rate). Pushing to 80ms failed due to tight wire propagation limits.

### 3. Maximized Proactive Redundancy - 14/15 Cycle (80ms & 81ms)

* **Change**: Expanded the duplication frequency to a 14/15 duty cycle (`seq % 15 != 0`), squeezing the wire throughput up to 1.98x.
* **Why**: To utilize the remaining 0.05x chunk of unallocated bandwidth overhead budget, injecting 50 additional safety packets over the core stream to protect dropped slots.
* **Observation**: Shaved the absolute physical floor of Profile B down to **81 ms**, passing with an optimized **0.80% miss rate** and **1.98x overhead**.

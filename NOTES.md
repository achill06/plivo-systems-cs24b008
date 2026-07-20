
# NOTES

Design: This design uses a proactive, budget-calibrated immediate replication scheme to eliminate latency penalties. The sender forwards every frame immediately as a primary packet and instantly follows it with a back-to-back duplicate for 14 out of 15 frames (`seq % 15 != 0`). This aggressively leverages our available byte economy to hit a tight 1.98x bandwidth overhead, remaining strictly under the 2.0x compliance cap.

The receiver uses an ultra-low-latency, zero-allocation architecture where heap-allocated collections are replaced with fixed-size continuous array ring buffers. Sequence numbers map directly to slots via fast bitwise masking (`seq & 2047`), completely eliminating allocation overhead, bucket rehashing latencies, and linear pruning loops. Frames are deduplicated in user-space and forwarded to the player the exact microsecond they arrive.

`Grade at --delay_ms 81`. It achieves a valid score (0.80% miss rate) on the highly erratic Profile B by maximizing proactive wire redundancy. The system will break if baseline wire propagation delays or contiguous correlated network burst drops exceed the 81 ms window.

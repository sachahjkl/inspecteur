# Darwin machine readings

Use Mach processor counters for both the overall and per-logical-processor graphs. Convert tick counts to nanoseconds before passing them to the shared sampler. Its denominator is the sum of all logical processors' time. A process using one of four logical processors therefore uses 25% of the machine. Keep each tick state's wrap independent.

Use Mach VM page counts and `hw.memsize`. Estimate available memory as free memory plus file-backed pages. The free count already includes speculative pages. Subtract that overlap before adding the file-backed count. Wired pages cannot be reclaimed; compressor pages count the physical storage of compressed data. Do not equate compressor storage with the original size of the compressed pages. Read swap separately from `vm.swapusage` so either memory or swap can be shown if the other query fails.

Read link counters from `NET_RT_IFLIST2`. Ventura rounds non-platform applications' byte counters down to KiB and narrows them to 32 bits. Extend one wrap per sample for the same interface. Multiple wraps between samples are indistinguishable. Use `getifaddrs` only for numeric IP addresses. Read cumulative disk bytes from the I/O Registry's block storage drivers. The duration of individual requests cannot give the percentage of time a disk was active because requests can overlap.

For `RTM_IFINFO2`, XNU writes the link address after the 160-byte `if_msghdr2`: a 32-byte prefix and 128-byte `if_data64`.
The outbound multicast field is present even when no caller uses it. Omitting it moves the link address and reads the wrong reset timestamp.
Bound the name, address and selector by the declared link address length, and bound that address by the route message.
Route messages can start on a four-byte boundary, so copy the headers before reading their fields.

Inspecteur requests all families and all interfaces with `NET_RT_IFLIST2`. The Ventura and macOS 26 sources checked
write `RTA_IFP` alone in the interface message for this query.
The serializer clears the address mask for each message. The two passes share the address vector.
`RTM_NEWADDR` carries a protocol address and optional netmask and broadcast or destination address.
`RTM_NEWMADDR2` resets the address vector and can add a mapped link-layer address in `RTAX_GATEWAY`.
Each mapped multicast entry precedes its referenced entry in the same list. With no family filter, the last multicast entry
therefore has no mapping and leaves the gateway slot clear. With no multicast entries, the slot stays clear.
XNU clears the protocol address, netmask and broadcast or destination slots at the end of each interface.
It assigns the interface slot again before serializing `RTM_IFINFO2`. Inspecteur skips the other messages by their lengths.

Publish a new link inventory only after a complete route read and decode. A successful empty reply removes the previous inventory.
A failed query, invalid route framing or invalid interface record leaves the last complete inventory in place.
Disk inventories still advance independently. IP addresses are optional metadata from a separate query.
Keep the existing sampling cadence. Inventory completeness does not stand in for counter availability.

All queries run in the existing sampling job. Mach out-of-line memory, interface lists and I/O Registry objects belong to one read. Keep CPU and link wrap state only across consecutive readings. A failed read, a reset or a missing device ends its history. The first reading after a gap sets the baseline; two consecutive readings are necessary for a rate. A measured zero rate or zero swap is valid.

Mission Control and the diagnosis use CPU availability to distinguish missing data from measured idle time.
The Health panel can report problems in other resources while CPU data is missing. It cannot certify a healthy system in that case.

The worker owns the live histories. It publishes a checked deep copy of the readings, including device names and addresses. The window exchanges that copy with the old one and keeps its chart cursor. The worker frees the retired copy. Neither the published copy nor the window owns the system readers.

Metal supplies an inventory on the worker. Its public API reports neither system-wide utilization nor device memory use. Keep the hardware in the device list without those graphs or a guessed power state. The demo supplies measured values from its simulated counters.

References: Ventura XNU [Mach host ABI](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/mach/host_info.h), [VM counts](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/mach/vm_statistics.h), [processor tick conversion](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/kern/processor.c), [interface messages](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/net/if.h), [interface counters](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/net/if_var.h), [route serialization](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/net/rtsock.c), and Apple's [IOKitLib](https://developer.apple.com/documentation/iokit/iokitlib_h).

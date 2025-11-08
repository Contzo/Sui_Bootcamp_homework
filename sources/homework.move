/// Module: homework
module homework::homework;

use std::u64;
use sui::clock::Clock;
use sui::event;

#[error]
const ECounterOverflow: vector<u8> = b"Counter overflow";

//Events
public struct CounterCreated has copy, drop, store {
    counter_id: ID,
    owner: address,
    timestamp: u64,
}

public struct CounterIncremented has copy, drop, store {
    counter_id: ID,
    new_value: u64,
}
public struct Counter has key {
    id: UID,
    owner: address, // doesn't really need this because this is an owned object, but it is a requirement requirement.
    value: u64,
    timestamp: u64,
}

// Construct a Counter and transfer it to the sender
public fun create_counter(clock: &Clock, ctx: &mut TxContext) {
    let owner = ctx.sender();
    let timestamp = clock.timestamp_ms();
    let counter = Counter {
        id: object::new(ctx),
        owner,
        value: 0,
        timestamp,
    };
    let counter_id = object::id(&counter);
    transfer::transfer(counter, ctx.sender());
    event::emit(CounterCreated {
        counter_id,
        owner,
        timestamp,
    })
}

/// Function that increases the value of a Counter objected
public fun increment(counter: &mut Counter) {
    // Check for counter overflow
    assert!(counter.value < u64::max_value!(), ECounterOverflow);

    let counter_id = object::id(counter);
    let new_value = counter.value + 1;
    counter.value = new_value;
    event::emit(CounterIncremented {
        counter_id,
        new_value,
    });
}

/// Returns the owner of the counter
public fun get_owner(counter: &Counter): address {
    counter.owner
}

/// Returns the timestamp when counter was created
public fun get_timestamp(counter: &Counter): u64 {
    counter.timestamp
}

/// Returns the current counter value (read-only)
public fun get_value(counter: &Counter): u64 {
    counter.value
}

/// Test helper: Set counter value for testing edge cases
#[test_only]
public fun set_value_for_testing(counter: &mut Counter, new_value: u64) {
    counter.value = new_value;
}

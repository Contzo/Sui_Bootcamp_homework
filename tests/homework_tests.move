#[test_only]
module homework::homework_tests;

use homework::homework::{Self, Counter};
use sui::clock;
use sui::test_scenario;

// Test 1: create_counter() functionality
#[test]
fun test_create_counter_functionality() {
    let owner = @0x1;
    let mut scenario = test_scenario::begin(owner);

    test_scenario::next_tx(&mut scenario, owner);
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let clock = clock::create_for_testing(ctx);
        homework::create_counter(&clock, test_scenario::ctx(&mut scenario));
        clock::destroy_for_testing(clock);
    };

    test_scenario::next_tx(&mut scenario, owner);
    {
        let counter = test_scenario::take_from_sender<Counter>(&scenario);

        assert!(counter.get_owner() == owner, 1);
        assert!(counter.get_value() == 0, 2);
        assert!(counter.get_timestamp() >= 0, 3);

        test_scenario::return_to_sender(&scenario, counter);
    };

    test_scenario::end(scenario);
}

// Test 2: increment() functionality
#[test]
fun test_increment_functionality() {
    let owner = @0x1;
    let mut scenario = test_scenario::begin(owner);

    test_scenario::next_tx(&mut scenario, owner);
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let clock = clock::create_for_testing(ctx);
        homework::create_counter(&clock, test_scenario::ctx(&mut scenario));
        clock::destroy_for_testing(clock);
    };

    test_scenario::next_tx(&mut scenario, owner);
    {
        let mut counter = test_scenario::take_from_sender<Counter>(&scenario);

        let initial = homework::get_value(&counter);
        homework::increment(&mut counter);
        assert!(counter.get_value() == initial + 1, 4);

        // TEST increment() multiple times
        homework::increment(&mut counter);
        homework::increment(&mut counter);
        assert!(counter.get_value() == initial + 3, 5);

        test_scenario::return_to_sender(&scenario, counter);
    };

    test_scenario::end(scenario);
}

// Test 3: get_value() functionality
#[test]
fun test_get_value_functionality() {
    let owner = @0x1;
    let mut scenario = test_scenario::begin(owner);

    test_scenario::next_tx(&mut scenario, owner);
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let clock = clock::create_for_testing(ctx);
        homework::create_counter(&clock, test_scenario::ctx(&mut scenario));
        clock::destroy_for_testing(clock);
    };

    test_scenario::next_tx(&mut scenario, owner);
    {
        let mut counter = test_scenario::take_from_sender<Counter>(&scenario);

        assert!(counter.get_value() == 0, 6);

        homework::increment(&mut counter);
        assert!(homework::get_value(&counter) == 1, 7);

        homework::increment(&mut counter);
        assert!(homework::get_value(&counter) == 2, 8);

        let v1 = homework::get_value(&counter);
        let v2 = homework::get_value(&counter);
        assert!(v1 == v2, 9);

        test_scenario::return_to_sender(&scenario, counter);
    };

    test_scenario::end(scenario);
}

// Test 4: Overflow protection
#[test]
#[expected_failure(abort_code = homework::ECounterOverflow)]
fun test_overflow_protection() {
    let owner = @0x1;
    let mut scenario = test_scenario::begin(owner);

    test_scenario::next_tx(&mut scenario, owner);
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let clock = clock::create_for_testing(ctx);
        homework::create_counter(&clock, test_scenario::ctx(&mut scenario));
        clock::destroy_for_testing(clock);
    };

    test_scenario::next_tx(&mut scenario, owner);
    {
        let mut counter = test_scenario::take_from_sender<Counter>(&scenario);

        // Set to max value using the test helper
        homework::set_value_for_testing(&mut counter, 18446744073709551615); // u64 max

        homework::increment(&mut counter);

        test_scenario::return_to_sender(&scenario, counter);
    };

    test_scenario::end(scenario);
}

// Additional simple test for multiple increments
#[test]
fun test_multiple_increments() {
    let owner = @0x1;
    let mut scenario = test_scenario::begin(owner);

    test_scenario::next_tx(&mut scenario, owner);
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let clock = clock::create_for_testing(ctx);
        homework::create_counter(&clock, test_scenario::ctx(&mut scenario));
        clock::destroy_for_testing(clock);
    };

    // Increment 5 times
    test_scenario::next_tx(&mut scenario, owner);
    {
        let mut counter = test_scenario::take_from_sender<Counter>(&scenario);

        homework::increment(&mut counter);
        homework::increment(&mut counter);
        homework::increment(&mut counter);
        homework::increment(&mut counter);
        homework::increment(&mut counter);

        assert!(homework::get_value(&counter) == 5, 10);

        test_scenario::return_to_sender(&scenario, counter);
    };

    test_scenario::end(scenario);
}

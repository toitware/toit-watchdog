// Copyright (C) 2026 Toitware ApS.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/LICENSE file.

import monitor
import watchdog show *

import .util

/**
Tests that a watchdog works, if it is started while the last running one is
  stopped.
*/
main:
  run-test: | client/WatchdogServiceClient granularity-ms/int system-dog/FakeSystemWatchdog |
    first := client.create "first"
    second := client.create "second"
    first.start --s=1
    sleep --ms=100
    // Both requests are on the way at the same time.
    done := monitor.Semaphore
    task::
      first.stop
      done.up
    task::
      second.start --s=1
      done.up
    2.repeat: done.down
    first.close
    // Nobody feeds the second watchdog, so the system must reboot.
    system-dog.signal.wait: system-dog.reboot-initiated

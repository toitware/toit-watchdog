// Copyright (C) 2026 Toitware ApS.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/LICENSE file.

import expect show *
import watchdog show WatchdogServiceClient

import .util

main:
  run-test: |client ms system-dog| test-replaced client ms system-dog

// Closing a stopped watchdog must not affect a new one with the same name.
test-replaced client/WatchdogServiceClient ms/int system-dog/FakeSystemWatchdog:
  dog := client.create "toit.io/test/replaced"
  dog.start --s=1
  dog.stop

  dog2 := client.create "toit.io/test/replaced"
  dog2.start --s=1
  dog.close

  // Nobody feeds the new watchdog.
  sleep --ms=2_500
  expect system-dog.reboot-initiated

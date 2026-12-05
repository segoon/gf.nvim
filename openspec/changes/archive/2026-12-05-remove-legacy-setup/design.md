# Design

Remove the callback-list branch from setup and dispatch. Setup validates its options before changing activation, so a rejected matchers field preserves existing mappings. Health and registry queries use the same active provider state as dispatch. The ya.make provider reads context directly from the buffer.

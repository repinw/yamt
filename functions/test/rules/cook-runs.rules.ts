import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import firebase from 'firebase/compat/app';

import { account, encrypted, rulesEnvironment, seedHousehold } from './rules-env';

// Acceptance tests R1b, R2b and R3 of lib/features/kochmodus/CRITERIA.md
// ("Jedes Kochen ist ein eigener Kochvorgang"). The plaintext field next to
// the encrypted payload is `generation`.

let env: RulesTestEnvironment;

before(async () => {
  env = await rulesEnvironment();
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await seedHousehold(env, 'h1', 'admin', ['member']);
});

const runPath = 'households/h1/cook_runs/recipe-t1';

/** Stores the cooking at the run path, bypassing the rules. */
async function seedRun(generation?: string, extra: Record<string, unknown> = {}): Promise<void> {
  await env.withSecurityRulesDisabled(async (context) => {
    await context
      .firestore()
      .doc(runPath)
      .set(
        generation === undefined
          ? { ...encrypted, ...extra }
          : { ...encrypted, generation, ...extra },
      );
  });
}

/** The stored document, bypassing the rules. */
async function storedRun(): Promise<Record<string, unknown> | undefined> {
  let data: Record<string, unknown> | undefined;
  await env.withSecurityRulesDisabled(async (context) => {
    data = (await context.firestore().doc(runPath).get()).data();
  });
  return data;
}

const member = () => account(env, 'member').firestore();

/** A new payload, as every change of the cooking writes one. */
const changed = { payload: 'ciphertext-changed' };

describe('cook_runs: generation of a cooking', () => {
  it('R1b: a change carrying a different generation than the stored one is refused', async () => {
    await seedRun('g2');
    await assertFails(member().doc(runPath).update({ ...changed, generation: 'g1' }));
    await assertSucceeds(member().doc(runPath).get());
    const data = await storedRun();
    if (data?.generation !== 'g2' || data.payload !== 'ciphertext') {
      throw new Error(`stored cooking changed: ${JSON.stringify(data)}`);
    }
  });

  it('R1b: a change carrying the stored generation is allowed', async () => {
    await seedRun('g2');
    await assertSucceeds(member().doc(runPath).update({ ...changed, generation: 'g2' }));
  });

  it('R1b: a change of a cooking that ended (no stored cooking) is refused', async () => {
    await assertFails(member().doc(runPath).update({ ...changed, generation: 'g1' }));
    if ((await storedRun()) !== undefined) throw new Error('the ended cooking came back');
  });

  it('R2b: a new cooking with a generation is allowed and stores it in plain text', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, generation: 'g1' }));
    const data = await storedRun();
    if (data?.generation !== 'g1' || data.payload !== 'ciphertext') {
      throw new Error(`generation not stored in plain text: ${JSON.stringify(data)}`);
    }
  });

  it('R2b: a change of a cooking with "g1" carrying "g1" is allowed', async () => {
    await seedRun('g1');
    await assertSucceeds(member().doc(runPath).update({ ...changed, generation: 'g1' }));
  });

  it('R2b: a change of a cooking with "g1" carrying "g2" is refused', async () => {
    await seedRun('g1');
    await assertFails(member().doc(runPath).update({ ...changed, generation: 'g2' }));
  });

  it('R2b: the rest of the new cooking stays encrypted (a plaintext extra field is refused)', async () => {
    await assertFails(
      member().doc(runPath).set({ ...encrypted, generation: 'g1', name: 'Linsensuppe' }),
    );
  });

  it('R3: no generation stored, a change without one (old app) is allowed and stores none', async () => {
    await seedRun();
    await assertSucceeds(member().doc(runPath).update(changed));
    if (Object.hasOwn((await storedRun()) ?? {}, 'generation')) {
      throw new Error('a generation appeared');
    }
  });

  it('R3: no generation stored, a change by the new app (sends none, as read) is allowed and stores none', async () => {
    await seedRun();
    await assertSucceeds(member().doc(runPath).update(changed));
    if (Object.hasOwn((await storedRun()) ?? {}, 'generation')) {
      throw new Error('a generation appeared');
    }
  });

  it('R3: generation "g1" stored, a change without a generation (old app) is allowed and keeps "g1"', async () => {
    await seedRun('g1');
    await assertSucceeds(member().doc(runPath).update(changed));
    if ((await storedRun())?.generation !== 'g1') throw new Error('generation changed');
  });

  it('R3: no cooking stored, a new cooking without a generation (old app) is allowed', async () => {
    await assertSucceeds(member().doc(runPath).set(encrypted));
    if (Object.hasOwn((await storedRun()) ?? {}, 'generation')) {
      throw new Error('a generation appeared');
    }
  });

  it('R3: generation "g1" stored, a change that removes the generation is refused', async () => {
    await seedRun('g1');
    await assertFails(
      member()
        .doc(runPath)
        .update({ ...changed, generation: firebase.firestore.FieldValue.delete() }),
    );
    if ((await storedRun())?.generation !== 'g1') throw new Error('generation changed');
  });

  it('R3: generation "g1" stored, a change that sets "g2" is refused', async () => {
    await seedRun('g1');
    await assertFails(member().doc(runPath).update({ ...changed, generation: 'g2' }));
    if ((await storedRun())?.generation !== 'g1') throw new Error('generation changed');
  });

  it('R2b: a new app set over a cooking with another generation is refused', async () => {
    await seedRun('g2');
    await assertFails(member().doc(runPath).set({ ...encrypted, generation: 'g1' }));
    if ((await storedRun())?.generation !== 'g2') throw new Error('generation changed');
  });

  it('R2b: a generation that is not a string is refused on create', async () => {
    await assertFails(member().doc(runPath).set({ ...encrypted, generation: 7 }));
  });

  it('R2b: a generation longer than 64 characters is refused on create', async () => {
    await assertFails(member().doc(runPath).set({ ...encrypted, generation: 'g'.repeat(65) }));
  });

  it('R2b: a generation of 64 characters is allowed on create', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, generation: 'g'.repeat(64) }));
  });
});

// Step 1 of #1028 (P29, F22, F23 of lib/features/kochmodus/CRITERIA.md and
// lib/features/cookbook_new/CRITERIA.md): two more plaintext fields next to
// `payload` and `generation`. `version_id` is the Fassung the cooking started
// with and never changes; `not_weighed` lists the lines "zählt nicht mit" and
// changes with the cooking.
const versioned = { version_id: 'v-1', not_weighed: ['line-1'] };

const ids = (count: number) => Array.from({ length: count }, (_, index) => `line-${index}`);

async function expectStored(expected: Record<string, unknown>): Promise<void> {
  const data = await storedRun();
  for (const [key, value] of Object.entries(expected)) {
    if (JSON.stringify(data?.[key]) !== JSON.stringify(value)) {
      throw new Error(`${key} is not ${JSON.stringify(value)}: ${JSON.stringify(data)}`);
    }
  }
}

describe('cook_runs: Fassung and lines "zählt nicht mit"', () => {
  it('P29: a new cooking with both fields is allowed and stores them in plain text', async () => {
    await assertSucceeds(
      member().doc(runPath).set({ ...encrypted, generation: 'g1', ...versioned }),
    );
    await expectStored({ generation: 'g1', ...versioned });
  });

  it('P29: a new cooking with both fields and no generation is allowed', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, ...versioned }));
  });

  it('P29: a new cooking with only `version_id` is allowed', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, version_id: 'last-cook' }));
  });

  it('P29: a new cooking with only `not_weighed`, also an empty list, is allowed', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, not_weighed: [] }));
  });

  it('P29: a new cooking without them is allowed', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, generation: 'g1' }));
    await assertSucceeds(member().doc('households/h1/cook_runs/recipe-t2').set(encrypted));
  });

  it('P29: a `version_id` that is a number is refused', async () => {
    await assertFails(member().doc(runPath).set({ ...encrypted, version_id: 7 }));
  });

  it('P29: a `version_id` over 64 characters is refused, 64 are allowed', async () => {
    await assertFails(member().doc(runPath).set({ ...encrypted, version_id: 'v'.repeat(65) }));
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, version_id: 'v'.repeat(64) }));
  });

  it('P29: a `not_weighed` that is no list is refused', async () => {
    await assertFails(member().doc(runPath).set({ ...encrypted, not_weighed: 'line-1' }));
    await assertFails(member().doc(runPath).set({ ...encrypted, not_weighed: { 'line-1': true } }));
  });

  it('P29: a `not_weighed` over 500 entries is refused, 500 are allowed', async () => {
    await assertFails(member().doc(runPath).set({ ...encrypted, not_weighed: ids(501) }));
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, not_weighed: ids(500) }));
  });

  it('P29: an unknown extra field is still refused, with both fields', async () => {
    await assertFails(
      member()
        .doc(runPath)
        .set({ ...encrypted, generation: 'g1', ...versioned, name: 'Linsensuppe' }),
    );
  });

  it('F22: a change that sets another `version_id` is refused', async () => {
    await seedRun('g1', versioned);
    await assertFails(
      member()
        .doc(runPath)
        .update({ ...changed, generation: 'g1', version_id: 'v-2', not_weighed: ['line-1'] }),
    );
    await expectStored({ version_id: 'v-1' });
  });

  it('F22: a change that adds a `version_id` to a cooking without one is refused', async () => {
    await seedRun('g1', { not_weighed: [] });
    await assertFails(
      member().doc(runPath).update({ ...changed, generation: 'g1', version_id: 'v-1' }),
    );
  });

  it('F22: a change that adds a `version_id` to a cooking without both fields is refused', async () => {
    await seedRun('g1');
    await assertFails(
      member().doc(runPath).update({ ...changed, generation: 'g1', version_id: 'v-1' }),
    );
  });

  it('F22: a change that removes the `version_id` is refused', async () => {
    await seedRun('g1', versioned);
    await assertFails(
      member()
        .doc(runPath)
        .update({
          ...changed,
          generation: 'g1',
          version_id: firebase.firestore.FieldValue.delete(),
        }),
    );
    await expectStored({ version_id: 'v-1' });
  });

  it('F22: a change that keeps the `version_id` is allowed', async () => {
    await seedRun('g1', versioned);
    await assertSucceeds(
      member()
        .doc(runPath)
        .update({ ...changed, generation: 'g1', version_id: 'v-1', not_weighed: ['line-1'] }),
    );
  });

  it('P29: a change of `not_weighed` is allowed', async () => {
    await seedRun('g1', versioned);
    await assertSucceeds(
      member()
        .doc(runPath)
        .update({
          ...changed,
          generation: 'g1',
          version_id: 'v-1',
          not_weighed: ['line-1', 'line-2'],
        }),
    );
    await expectStored({ not_weighed: ['line-1', 'line-2'], version_id: 'v-1' });
    await assertSucceeds(
      member()
        .doc(runPath)
        .update({ ...changed, generation: 'g1', version_id: 'v-1', not_weighed: [] }),
    );
    await expectStored({ not_weighed: [] });
  });

  it('P29: a change that adds `not_weighed` to a cooking without it is allowed', async () => {
    await seedRun('g1');
    await assertSucceeds(
      member().doc(runPath).update({ ...changed, generation: 'g1', not_weighed: ['line-1'] }),
    );
    await expectStored({ not_weighed: ['line-1'] });
  });

  it('P29: a change with a malformed `not_weighed` is refused', async () => {
    await seedRun('g1', versioned);
    await assertFails(
      member()
        .doc(runPath)
        .update({ ...changed, generation: 'g1', version_id: 'v-1', not_weighed: 'line-1' }),
    );
    await assertFails(
      member()
        .doc(runPath)
        .update({ ...changed, generation: 'g1', version_id: 'v-1', not_weighed: ids(501) }),
    );
  });

  it('P29: a change with the wrong generation is still refused on a cooking with both fields', async () => {
    await seedRun('g1', versioned);
    await assertFails(
      member()
        .doc(runPath)
        .update({ ...changed, generation: 'g2', version_id: 'v-1', not_weighed: ['line-1'] }),
    );
  });
});

describe('cook_runs: the write shapes of app version 3.11.1', () => {
  it('F23: a new cooking with only a payload is allowed', async () => {
    await assertSucceeds(member().doc(runPath).set(encrypted));
  });

  it('F23: an update with only a payload on a cooking with both fields is allowed and keeps them', async () => {
    await seedRun('g1', versioned);
    await assertSucceeds(member().doc(runPath).update(changed));
    await expectStored({ payload: 'ciphertext-changed', generation: 'g1', ...versioned });
  });

  it('F23: an update with only a payload on a cooking with both fields and no generation is allowed and keeps them', async () => {
    await seedRun(undefined, versioned);
    await assertSucceeds(member().doc(runPath).update(changed));
    await expectStored({ payload: 'ciphertext-changed', ...versioned });
  });

  it('F23: an update with only a payload on a cooking without the fields is allowed', async () => {
    await seedRun('g1');
    await assertSucceeds(member().doc(runPath).update(changed));
    await expectStored({ payload: 'ciphertext-changed', generation: 'g1' });
    const data = await storedRun();
    if (Object.hasOwn(data ?? {}, 'version_id') || Object.hasOwn(data ?? {}, 'not_weighed')) {
      throw new Error(`a field appeared: ${JSON.stringify(data)}`);
    }
  });

  it('F23: an update with only a payload on a cooking without generation and fields is allowed', async () => {
    await seedRun();
    await assertSucceeds(member().doc(runPath).update(changed));
  });
});

// `details`: a second encrypted text next to `payload` (names of swapped
// foods, so never plaintext). Optional; once stored it stays.
describe('cook_runs: details', () => {
  const withDetails = { ...versioned, details: 'ciphertext-details' };

  it('a new cooking with `details` as a string is allowed, alone and with the other fields', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, details: 'ciphertext-details' }));
    await assertSucceeds(
      member()
        .doc('households/h1/cook_runs/recipe-t2')
        .set({ ...encrypted, generation: 'g1', ...withDetails }),
    );
  });

  it('a new cooking without `details` is allowed', async () => {
    await assertSucceeds(member().doc(runPath).set({ ...encrypted, generation: 'g1', ...versioned }));
  });

  it('a `details` that is a number, a map or a list is refused', async () => {
    await assertFails(member().doc(runPath).set({ ...encrypted, details: 7 }));
    await assertFails(member().doc(runPath).set({ ...encrypted, details: { a: 'b' } }));
    await assertFails(member().doc(runPath).set({ ...encrypted, details: ['x'] }));
  });

  it('an unknown extra field is still refused, with `details`', async () => {
    await assertFails(
      member().doc(runPath).set({ ...encrypted, details: 'ciphertext-details', name: 'Linsensuppe' }),
    );
  });

  it('an update that adds `details` is allowed', async () => {
    await seedRun('g1', versioned);
    await assertSucceeds(
      member().doc(runPath).update({ ...changed, generation: 'g1', ...withDetails }),
    );
    await expectStored({ details: 'ciphertext-details' });
  });

  it('an update that changes or repeats `details` is allowed', async () => {
    await seedRun('g1', withDetails);
    await assertSucceeds(
      member().doc(runPath).update({ ...changed, generation: 'g1', ...withDetails }),
    );
    await assertSucceeds(
      member()
        .doc(runPath)
        .update({ ...changed, generation: 'g1', ...versioned, details: 'ciphertext-other' }),
    );
    await expectStored({ details: 'ciphertext-other' });
  });

  it('an update with a malformed `details` is refused', async () => {
    await seedRun('g1', withDetails);
    await assertFails(
      member().doc(runPath).update({ ...changed, generation: 'g1', ...versioned, details: 7 }),
    );
  });

  it('F23: an update of 3.11.1 with only a payload on a cooking with `details` is allowed and keeps it', async () => {
    await seedRun('g1', withDetails);
    await assertSucceeds(member().doc(runPath).update(changed));
    await expectStored({ payload: 'ciphertext-changed', generation: 'g1', ...withDetails });
  });

  it('an update that removes `details` is refused', async () => {
    await seedRun('g1', withDetails);
    await assertFails(
      member()
        .doc(runPath)
        .update({
          ...changed,
          generation: 'g1',
          details: firebase.firestore.FieldValue.delete(),
        }),
    );
    await expectStored({ details: 'ciphertext-details' });
  });
});

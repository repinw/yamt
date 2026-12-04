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
async function seedRun(generation?: string): Promise<void> {
  await env.withSecurityRulesDisabled(async (context) => {
    await context
      .firestore()
      .doc(runPath)
      .set(generation === undefined ? encrypted : { ...encrypted, generation });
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

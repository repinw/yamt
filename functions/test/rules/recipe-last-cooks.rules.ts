import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

import { account, encrypted, rulesEnvironment, seedHousehold } from './rules-env';

// The last cooking of a recipe (lib/features/cookbook_new/CRITERIA.md, LK1,
// LK5, LK9): households/{id}/recipe_last_cooks/{recipeId-and-version}, one
// encrypted document, written like prepared_meal_templates. A refused write
// loses only the last cooking's values (LK5).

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
  // outsider belongs to no household
  await env.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc('users/outsider').set({ uid: 'outsider' });
  });
});

const path = 'households/h1/recipe_last_cooks/linsensuppe-original';
const collection = 'households/h1/recipe_last_cooks';

async function seed(): Promise<void> {
  await env.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc(path).set(encrypted);
  });
}

describe('recipe_last_cooks', () => {
  for (const [name, uid] of [
    ['the admin', 'admin'],
    ['a member', 'member'],
  ]) {
    it(`${name} reads, writes an encrypted document, changes and deletes it`, async () => {
      const db = account(env, uid).firestore();
      await assertSucceeds(db.doc(path).set(encrypted));
      await assertSucceeds(db.doc(path).get());
      await assertSucceeds(db.collection(collection).get());
      await assertSucceeds(db.doc(path).set({ payload: 'ciphertext-2' }));
      await assertSucceeds(db.doc(path).update({ payload: 'ciphertext-3' }));
      await assertSucceeds(db.doc(path).delete());
    });
  }

  it('a member reads a document that another member wrote', async () => {
    await seed();
    await assertSucceeds(account(env, 'member').firestore().doc(path).get());
  });

  it('a user outside the household reads, writes, and deletes nothing', async () => {
    await seed();
    const db = account(env, 'outsider').firestore();
    await assertFails(db.doc(path).get());
    await assertFails(db.collection(collection).get());
    await assertFails(db.doc(path).set(encrypted));
    await assertFails(db.doc('households/h1/recipe_last_cooks/other').set(encrypted));
    await assertFails(db.doc(path).delete());
  });

  it('a user who signed in without a profile reads and writes nothing', async () => {
    await seed();
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.doc(path).get());
    await assertFails(db.doc(path).set(encrypted));
  });

  it('a member of another household reads and writes nothing', async () => {
    await seedHousehold(env, 'h2', 'other-admin');
    await seed();
    const db = account(env, 'other-admin').firestore();
    await assertFails(db.doc(path).get());
    await assertFails(db.doc(path).set(encrypted));
    await assertFails(db.doc(path).delete());
  });

  it('refuses a plaintext field next to the payload', async () => {
    const db = account(env, 'member').firestore();
    await assertFails(db.doc(path).set({ ...encrypted, recipe_id: 'linsensuppe' }));
    await assertFails(db.doc(path).set({ ...encrypted, kcal: 466 }));
    await assertFails(db.doc(path).set({ ...encrypted, cooked_at: new Date() }));
  });

  it('refuses a change that adds a plaintext field', async () => {
    await seed();
    const db = account(env, 'member').firestore();
    await assertFails(db.doc(path).update({ payload: 'ciphertext-2', kcal: 466 }));
  });

  it('refuses a document without a payload string', async () => {
    const db = account(env, 'member').firestore();
    await assertFails(db.doc(path).set({}));
    await assertFails(db.doc(path).set({ payload: 42 }));
    await assertFails(db.doc(path).set({ kcal: 466 }));
  });

  it('keeps the neighbours as they are: a last cooking does not open prepared_meals', async () => {
    const db = account(env, 'outsider').firestore();
    await assertFails(db.doc('households/h1/prepared_meals/m1').set(encrypted));
  });
});

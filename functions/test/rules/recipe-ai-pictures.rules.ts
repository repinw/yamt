import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

import { account, encrypted, rulesEnvironment, seedHousehold } from './rules-env';

// The AI picture of a recipe: households/{id}/recipe_ai_pictures/{recipeId},
// one encrypted document. The payload holds the address of the picture and how
// often making one was tried; nothing of it is plaintext. Written like
// recipe_last_cooks and recipe_versions.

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

const path = 'households/h1/recipe_ai_pictures/linsensuppe';
const collection = 'households/h1/recipe_ai_pictures';

async function seed(): Promise<void> {
  await env.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc(path).set(encrypted);
  });
}

describe('recipe_ai_pictures', () => {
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

  it('a member reads a missing document and creates it in one transaction', async () => {
    const db = account(env, 'member').firestore();
    await assertSucceeds(
      db.runTransaction(async (tx) => {
        const snap = await tx.get(db.doc(path));
        if (snap.exists) throw new Error('document should not exist yet');
        tx.set(db.doc(path), encrypted);
      }),
    );
    await assertSucceeds(db.doc(path).get());
  });

  it('a user outside the household reads, writes, and deletes nothing', async () => {
    await seed();
    const db = account(env, 'outsider').firestore();
    await assertFails(db.doc(path).get());
    await assertFails(db.collection(collection).get());
    await assertFails(db.doc(path).set(encrypted));
    await assertFails(db.doc('households/h1/recipe_ai_pictures/other').set(encrypted));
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
    await assertFails(db.doc(path).set({ ...encrypted, url: 'https://example.com/a.png' }));
    await assertFails(db.doc(path).set({ ...encrypted, tries: 2 }));
    await assertFails(db.doc(path).set({ ...encrypted, recipe_id: 'linsensuppe' }));
  });

  it('refuses a change that adds a plaintext field', async () => {
    await seed();
    const db = account(env, 'member').firestore();
    await assertFails(db.doc(path).update({ payload: 'ciphertext-2', tries: 2 }));
  });

  it('refuses a document without a payload string', async () => {
    const db = account(env, 'member').firestore();
    await assertFails(db.doc(path).set({}));
    await assertFails(db.doc(path).set({ payload: 42 }));
    await assertFails(db.doc(path).set({ tries: 2 }));
  });
});

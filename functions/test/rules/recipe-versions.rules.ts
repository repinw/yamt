import { after, before, beforeEach, describe, it } from 'node:test';

import { assertFails, assertSucceeds, RulesTestEnvironment } from '@firebase/rules-unit-testing';

import { account, encrypted, rulesEnvironment, seedHousehold } from './rules-env';

// Step 2 of #1028: the household collection `recipe_versions` holds the own
// versions ("Fassungen") of a recipe, at households/{householdId}/
// recipe_versions/{versionId}. Like `prepared_meal_templates`, a document is
// only an encrypted `payload`, no plaintext field.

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
  await env.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc('users/outsider').set({ uid: 'outsider' });
  });
});

const path = 'households/h1/recipe_versions/v1';
const collectionPath = 'households/h1/recipe_versions';

async function seed(): Promise<void> {
  await env.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc(path).set(encrypted);
  });
}

const member = () => account(env, 'member').firestore();

describe('recipe_versions of a household', () => {
  it('lets a member create, read, list, update and delete a version', async () => {
    await assertSucceeds(member().doc(path).set(encrypted));
    await assertSucceeds(member().doc(path).get());
    await assertSucceeds(member().collection(collectionPath).get());
    await assertSucceeds(member().doc(path).update({ payload: 'ciphertext-changed' }));
    await assertSucceeds(member().doc(path).delete());
  });

  it('lets the admin of the household do the same', async () => {
    const admin = account(env, 'admin').firestore();
    await assertSucceeds(admin.doc(path).set(encrypted));
    await assertSucceeds(admin.doc(path).get());
    await assertSucceeds(admin.collection(collectionPath).get());
    await assertSucceeds(admin.doc(path).delete());
  });

  it('keeps someone outside the household out', async () => {
    await seed();
    const outsider = account(env, 'outsider').firestore();
    await assertFails(outsider.doc(path).get());
    await assertFails(outsider.collection(collectionPath).get());
    await assertFails(outsider.doc(path).set(encrypted));
    await assertFails(outsider.doc(path).update({ payload: 'ciphertext-changed' }));
    await assertFails(outsider.doc(path).delete());
  });

  it('keeps a signed-out user out', async () => {
    await seed();
    const anonymous = env.unauthenticatedContext().firestore();
    await assertFails(anonymous.doc(path).get());
    await assertFails(anonymous.collection(collectionPath).get());
    await assertFails(anonymous.doc(path).set(encrypted));
    await assertFails(anonymous.doc(path).update({ payload: 'ciphertext-changed' }));
    await assertFails(anonymous.doc(path).delete());
  });

  it('refuses a plaintext extra field on create and on update', async () => {
    await assertFails(member().doc(path).set({ ...encrypted, recipe_id: 't1' }));
    await assertFails(member().doc(path).set({ ...encrypted, name: 'Mit Hähnchenhack' }));
    await seed();
    await assertFails(member().doc(path).update({ ...encrypted, name: 'Mit Hähnchenhack' }));
    await assertFails(member().doc(path).update({ recipe_id: 't1' }));
  });

  it('refuses a document without a payload or with a payload that is no string', async () => {
    await assertFails(member().doc(path).set({}));
    await assertFails(member().doc(path).set({ payload: 42 }));
    await assertFails(member().doc(path).set({ payload: ['ciphertext'] }));
    await seed();
    await assertFails(member().doc(path).update({ payload: 42 }));
  });

  it('keeps the versions of another household away from a member', async () => {
    await seedHousehold(env, 'h2', 'other');
    await env.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc('households/h2/recipe_versions/v1').set(encrypted);
    });
    await assertFails(member().doc('households/h2/recipe_versions/v1').get());
    await assertFails(member().doc('households/h2/recipe_versions/v2').set(encrypted));
  });
});

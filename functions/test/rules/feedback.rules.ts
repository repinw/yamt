import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  RulesTestContext,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

import { account, guest, inHours, rulesEnvironment, serverTime } from './rules-env';

// A Meldung: feedback/{id} with its pictures in Storage under
// feedback/{uid}/{id}/. The user sends it once and reads the own ones; only
// the admin claim reads all and sets the state and the answer (feedback
// criteria K12, K13, K20, W1, W4, W5).

let env: RulesTestEnvironment;

before(async () => {
  env = await rulesEnvironment();
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
});

/** The developer's account, with the admin claim. */
const admin = () => env.authenticatedContext('dev', { admin: true });

const report = (overrides: Record<string, unknown> = {}) => ({
  uid: 'ada',
  text: 'Der Scanner erkennt diese Packung nicht.',
  pictures: ['a1.jpg', 'b2.jpg'],
  app_version: '3.12.0',
  platform: 'android',
  page: '/home/calories',
  language: 'de',
  created_at: serverTime(),
  status: 'new',
  ...overrides,
});

const path = 'feedback/m1';

async function seed(overrides: Record<string, unknown> = {}): Promise<void> {
  await env.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc(path).set(report(overrides));
  });
}

describe('feedback: sending', () => {
  it('lets a user and a guest send a report of their own', async () => {
    await assertSucceeds(account(env, 'ada').firestore().doc(path).set(report()));
    await assertSucceeds(
      guest(env, 'gast').firestore().doc('feedback/m2').set(report({ uid: 'gast', pictures: [] })),
    );
  });

  it('lets the app check in a transaction whether a report is there already', async () => {
    const db = account(env, 'ada').firestore();
    await assertSucceeds(
      db.runTransaction(async (tx) => {
        const existing = await tx.get(db.doc(path));
        if (!existing.exists) {
          tx.set(db.doc(path), report());
        }
      }),
    );
  });

  it('refuses a report without sign-in or in the name of someone else', async () => {
    await assertFails(env.unauthenticatedContext().firestore().doc(path).set(report()));
    await assertFails(account(env, 'bob').firestore().doc(path).set(report()));
  });

  const refused: Record<string, Record<string, unknown>> = {
    'an empty text': { text: '' },
    'only spaces': { text: '   ' },
    'a text over 2000 characters': { text: 'a'.repeat(2001) },
    'four pictures': { pictures: ['1.jpg', '2.jpg', '3.jpg', '4.jpg'] },
    'a picture outside the own folder': { pictures: ['../bob/m1/a.jpg'] },
    'a picture name that is no string': { pictures: ['1.jpg', 7] },
    'an e-mail address': { email: 'ada@example.com' },
    'an answer of its own': { answer: 'Danke' },
    'a state other than new': { status: 'fixed' },
    'a time of the phone': { created_at: inHours(-1) },
    'a very long page': { page: '/'.repeat(201) },
  };
  for (const [name, overrides] of Object.entries(refused)) {
    it(`refuses ${name}`, async () => {
      await assertFails(account(env, 'ada').firestore().doc(path).set(report(overrides)));
    });
  }

  it('takes a text of exactly 2000 characters and three pictures', async () => {
    const full = report({ text: 'a'.repeat(2000), pictures: ['1.jpg', '2.jpg', '3.jpg'] });
    await assertSucceeds(account(env, 'ada').firestore().doc(path).set(full));
  });
});

describe('feedback: reading', () => {
  beforeEach(() => seed());

  it('lets a user read and list only the own reports', async () => {
    const ada = account(env, 'ada').firestore();
    await assertSucceeds(ada.doc(path).get());
    await assertSucceeds(ada.collection('feedback').where('uid', '==', 'ada').get());
    await assertFails(ada.collection('feedback').get());
    await assertSucceeds(
      guest(env, 'gast').firestore().collection('feedback').where('uid', '==', 'gast').get(),
    );
    const bob = account(env, 'bob').firestore();
    await assertFails(bob.doc(path).get());
    await assertFails(bob.collection('feedback').where('uid', '==', 'ada').get());
  });

  it('lets the admin read all, and nobody whose claim is not true', async () => {
    await assertSucceeds(admin().firestore().collection('feedback').get());
    await assertSucceeds(admin().firestore().doc(path).get());
    for (const claim of [false, 'true', 1]) {
      const other = env.authenticatedContext('eve', { admin: claim });
      await assertFails(other.firestore().collection('feedback').get());
    }
  });
});

describe('feedback: state and answer', () => {
  beforeEach(() => seed());

  const doc = (context: RulesTestContext) => context.firestore().doc(path);

  it('lets the admin mark as read, answer and mark as fixed', async () => {
    await assertSucceeds(doc(admin()).update({ status: 'read' }));
    await assertSucceeds(doc(admin()).update({ answer: 'Danke!', news_at: serverTime() }));
    await assertSucceeds(
      doc(admin()).update({ status: 'fixed', fixed_version: '3.12', news_at: serverTime() }),
    );
  });

  it('refuses fixed without a version and an unknown state', async () => {
    await assertFails(doc(admin()).update({ status: 'fixed' }));
    await assertFails(doc(admin()).update({ status: 'fixed', fixed_version: '' }));
    await assertFails(doc(admin()).update({ status: 'closed' }));
  });

  it('refuses the admin to change what the user sent', async () => {
    await assertFails(doc(admin()).update({ text: 'anders' }));
    await assertFails(doc(admin()).update({ uid: 'bob' }));
    await assertFails(doc(admin()).update({ pictures: [] }));
  });

  it('refuses the user to change or delete a report', async () => {
    const ada = doc(account(env, 'ada'));
    await assertFails(ada.update({ text: 'anders' }));
    await assertFails(ada.update({ answer: 'Danke' }));
    await assertFails(ada.update({ status: 'read' }));
    await assertFails(ada.delete());
  });
});

describe('feedback: pictures', () => {
  const upload = (
    context: RulesTestContext,
    file: string,
    contentType = 'image/jpeg',
    size = 4,
  ) =>
    context
      .storage()
      .ref(file)
      .put(new Uint8Array(size), { contentType })
      .then(() => undefined);

  // Each case has its own path: the emulator still sees a file after
  // clearStorage.
  it('lets the owner upload once, read and delete', async () => {
    const file = 'feedback/ada/own/a.jpg';
    const ada = account(env, 'ada');
    await assertSucceeds(upload(ada, file));
    await assertFails(upload(ada, file, 'image/jpeg', 8));
    await assertSucceeds(ada.storage().ref(file).getMetadata());
    await assertSucceeds(ada.storage().ref(file).delete());
  });

  it('lets only the owner list the pictures of a report', async () => {
    const list = (context: RulesTestContext) =>
      context.storage().ref('feedback/ada/listed').listAll();
    await assertSucceeds(list(account(env, 'ada')));
    await assertFails(list(account(env, 'bob')));
  });

  it('refuses another folder, another type and 2 MB', async () => {
    const ada = account(env, 'ada');
    await assertFails(upload(ada, 'feedback/bob/m1/a.jpg'));
    await assertFails(upload(ada, 'feedback/ada/types/a.jpg', 'text/html'));
    await assertFails(upload(ada, 'feedback/ada/types/b.jpg', 'image/svg+xml'));
    await assertFails(upload(ada, 'feedback/ada/types/c.jpg', 'image/jpeg', 2 * 1024 * 1024));
    await assertFails(upload(env.unauthenticatedContext(), 'feedback/ada/types/d.jpg'));
  });

  it('lets only the owner and the admin read', async () => {
    const file = 'feedback/ada/readers/a.jpg';
    await env.withSecurityRulesDisabled((context) => upload(context, file));
    await assertSucceeds(admin().storage().ref(file).getMetadata());
    await assertFails(account(env, 'bob').storage().ref(file).getMetadata());
    await assertFails(env.unauthenticatedContext().storage().ref(file).getMetadata());
    await assertFails(admin().storage().ref(file).delete());
  });
});

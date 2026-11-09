import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, setDoc, getDoc, deleteDoc, collection, getDocs } from 'firebase/firestore';

// Emulator only: never connect these test identities or fixtures to production.
test('users can access only their own lists; stores and categories remain shared', async () => {
  assert.ok(process.env.FIRESTORE_EMULATOR_HOST, 'Start through firebase emulators:exec');
  const [host, port] = process.env.FIRESTORE_EMULATOR_HOST.split(':');
  const env = await initializeTestEnvironment({
    projectId: 'demo-shopping-list-security',
    firestore: { host, port: Number(port), rules: await readFile(new URL('../../firestore.rules', import.meta.url), 'utf8') },
  });
  try {
    await env.withSecurityRulesDisabled(async context => {
      await setDoc(doc(context.firestore(), 'users/alice/items/milk'), {name:'Leite',availableQuantity:1});
    });
    const alice = env.authenticatedContext('alice').firestore();
    const bob = env.authenticatedContext('bob').firestore();
    const guest = env.unauthenticatedContext().firestore();
    await assertSucceeds(getDoc(doc(alice,'users/alice/items/milk')));
    await assertSucceeds(getDocs(collection(alice,'users/alice/items')));
    await assertSucceeds(setDoc(doc(alice,'users/alice/items/bread'),{name:'Pão'}));
    await assertSucceeds(setDoc(doc(alice,'users/alice'),{email:'alice@example.test',userId:'alice'}));
    await assertSucceeds(deleteDoc(doc(alice,'users/alice/items/bread')));
    await assertFails(getDoc(doc(bob,'users/alice/items/milk')));
    await assertFails(getDocs(collection(bob,'users/alice/items')));
    await assertFails(setDoc(doc(bob,'users/alice/items/milk'),{name:'Alterado'}));
    await assertFails(deleteDoc(doc(bob,'users/alice/items/milk')));
    await assertFails(getDoc(doc(bob,'users/alice')));
    await assertFails(setDoc(doc(bob,'users/alice'),{email:'changed@example.test'}));
    await assertFails(deleteDoc(doc(bob,'users/alice')));
    await assertFails(getDoc(doc(guest,'users/alice/items/milk')));
    await assertFails(setDoc(doc(guest,'users/alice/items/milk'),{name:'Negado'}));
    await assertFails(deleteDoc(doc(guest,'users/alice/items/milk')));
    await assertFails(setDoc(doc(alice,'users/alice/private/nested'),{name:'Negado'}));
    await assertFails(getDoc(doc(alice,'users/alice/items/milk/private/nested')));
    for (const name of ['categories','layouts']) {
      await assertSucceeds(setDoc(doc(alice,`${name}/shared`),{name:'Partilhado'}));
      await assertSucceeds(getDoc(doc(bob,`${name}/shared`)));
      await assertSucceeds(getDocs(collection(bob,name)));
      await assertSucceeds(setDoc(doc(bob,`${name}/shared`),{name:'Atualizado'}));
      await assertSucceeds(deleteDoc(doc(bob,`${name}/shared`)));
      await assertFails(getDoc(doc(guest,`${name}/shared`)));
      await assertFails(setDoc(doc(guest,`${name}/guest`),{name:'Negado'}));
    }
    await assertFails(setDoc(doc(alice,'unexpected/path'),{name:'Negado'}));
  } finally {
    await env.cleanup();
  }
});

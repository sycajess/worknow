const fs = require("fs");
const path = require("path");
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require("@firebase/rules-unit-testing");
const {setDoc, doc, getDoc, updateDoc} = require("firebase/firestore");

const projectId = "worknow-rules-test";
const rules = fs.readFileSync(path.join(__dirname, "firestore.rules"), "utf8");

describe("Firestore rules 14.2", () => {
  let testEnv;

  beforeAll(async () => {
    testEnv = await initializeTestEnvironment({
      projectId,
      firestore: {rules},
    });
  });

  afterAll(async () => {
    await testEnv.cleanup();
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
  });

  test("employer can create own job posting; worker cannot", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      await setDoc(doc(db, "users", "employer1"), {uid: "employer1", role: "employer", email: "e@x.com"});
      await setDoc(doc(db, "users", "worker1"), {uid: "worker1", role: "worker", email: "w@x.com"});
    });

    const employerDb = testEnv.authenticatedContext("employer1").firestore();
    const workerDb = testEnv.authenticatedContext("worker1").firestore();

    await assertSucceeds(
      setDoc(doc(employerDb, "job_postings", "job1"), {
        employerUid: "employer1",
        status: "active",
      }),
    );
    await assertFails(
      setDoc(doc(workerDb, "job_postings", "job2"), {
        employerUid: "worker1",
        status: "active",
      }),
    );
  });

  test("signed-in user can read job and worker geo points", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      await setDoc(doc(db, "users", "worker1"), {
        uid: "worker1",
        role: "worker",
        email: "w@x.com",
      });
      await setDoc(doc(db, "job_geo_points", "job1"), {
        ownerUid: "employer1",
        lat: 40.7,
        lng: -74.0,
        updatedAt: new Date(),
      });
      await setDoc(doc(db, "worker_geo_points", "worker1"), {
        ownerUid: "worker1",
        lat: 40.71,
        lng: -74.01,
        updatedAt: new Date(),
      });
    });

    const workerDb = testEnv.authenticatedContext("worker1").firestore();
    await assertSucceeds(getDoc(doc(workerDb, "job_geo_points", "job1")));
    await assertSucceeds(getDoc(doc(workerDb, "worker_geo_points", "worker1")));
  });

  test("conversation message only by participant sender", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      await setDoc(doc(db, "users", "u1"), {uid: "u1", role: "worker", email: "u1@x.com"});
      await setDoc(doc(db, "users", "u2"), {uid: "u2", role: "employer", email: "u2@x.com"});
      await setDoc(doc(db, "matches", "m1"), {participantUids: ["u1", "u2"]});
      await setDoc(doc(db, "conversations", "c1"), {
        participantUids: ["u1", "u2"],
        matchId: "m1",
      });
    });

    const u1db = testEnv.authenticatedContext("u1").firestore();
    const outsiderDb = testEnv.authenticatedContext("u3").firestore();

    await assertSucceeds(
      setDoc(doc(u1db, "conversations/c1/messages", "msg1"), {
        conversationId: "c1",
        senderUid: "u1",
        type: "text",
        text: "hi",
      }),
    );
    await assertFails(
      setDoc(doc(outsiderDb, "conversations/c1/messages", "msg2"), {
        conversationId: "c1",
        senderUid: "u3",
        type: "text",
        text: "intrude",
      }),
    );
  });

  test("in-app notification only owner can mark read", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      await setDoc(doc(db, "users", "u1"), {uid: "u1", role: "worker", email: "u1@x.com"});
      await setDoc(doc(db, "users", "u2"), {uid: "u2", role: "worker", email: "u2@x.com"});
      await setDoc(doc(db, "users/u1/in_app_notifications", "n1"), {
        read: false,
        title: "hello",
      });
    });

    const ownerDb = testEnv.authenticatedContext("u1").firestore();
    const otherDb = testEnv.authenticatedContext("u2").firestore();

    await assertSucceeds(updateDoc(doc(ownerDb, "users/u1/in_app_notifications", "n1"), {read: true}));
    await assertFails(updateDoc(doc(otherDb, "users/u1/in_app_notifications", "n1"), {read: true}));
    await assertFails(updateDoc(doc(ownerDb, "users/u1/in_app_notifications", "n1"), {title: "tamper"}));
    await assertSucceeds(getDoc(doc(ownerDb, "users/u1/in_app_notifications", "n1")));
  });
});


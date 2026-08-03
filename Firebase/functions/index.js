import { onCall, HttpsError } from "firebase-functions/v2/https";
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";

initializeApp();

const db = getFirestore();

export const upsertMatch = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before saving matches.");
  }

  const { match } = request.data;
  if (!match?.id || !match?.paddleBagItemID) {
    throw new HttpsError("invalid-argument", "Match payload is missing required IDs.");
  }

  const userID = request.auth.uid;
  await db.collection("users").doc(userID).collection("matches").doc(match.id).set({
    ...match,
    updatedAt: FieldValue.serverTimestamp()
  }, { merge: true });

  return { ok: true };
});

export const friendLeaderboard = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before reading leaderboards.");
  }

  const userID = request.auth.uid;
  const edges = await db.collection("friendEdges").where("memberIDs", "array-contains", userID).get();
  const friendIDs = edges.docs.flatMap((doc) => doc.data().memberIDs).filter((id) => id !== userID);
  const memberIDs = [userID, ...new Set(friendIDs)].slice(0, 30);

  const profiles = await Promise.all(memberIDs.map(async (id) => {
    const profile = await db.collection("users").doc(id).get();
    const stats = await db.collection("users").doc(id).collection("aggregates").doc("stats").get();
    return { id, ...profile.data(), ...stats.data() };
  }));

  return { entries: profiles };
});

export const syncDuprRating = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before syncing DUPR.");
  }

  throw new HttpsError(
    "failed-precondition",
    "DUPR partner access is not configured. Store manual ratings until API credentials are approved."
  );
});

import request from 'supertest';
import { describe, expect, it } from 'vitest';

import { createApp } from '../src/app.js';
import { InMemoryStore } from '../src/store/inMemoryStore.js';

describe('Velo Backend API', () => {
  it('supports register -> initial goals -> habits -> mission claim -> rollover streak & freeze', async () => {
    const store = new InMemoryStore(true);
    const app = createApp(store, false);

    // 1. Register new user
    const regRes = await request(app).post('/api/auth/register').send({
      name: 'Sinta Wijaya',
      email: 'sinta@velo.id',
      password: 'Password123',
    });
    expect(regRes.status).toBe(201);
    expect(regRes.body.token).toBeTruthy();
    expect(regRes.body.user.hasCompletedInitialGoals).toBe(false);

    const token = regRes.body.token as string;
    const authHeader = { Authorization: `Bearer ${token}` };

    // 2. Set initial goals
    const goalsRes = await request(app)
      .patch('/api/users/me/goals')
      .set(authHeader)
      .send({
        hydrationGoalMl: 2000,
        stepsGoal: 8000,
      });
    expect(goalsRes.status).toBe(200);
    expect(goalsRes.body.user.hasCompletedInitialGoals).toBe(true);

    // 3. Add hydration (+2000 ml) & claim mission
    const hydRes = await request(app)
      .post('/api/habits/today/hydration')
      .set(authHeader)
      .send({ deltaMl: 2000 });
    expect(hydRes.status).toBe(200);
    expect(hydRes.body.habit.hydrationMl).toBe(2000);

    const claimRes = await request(app)
      .post('/api/habits/today/missions/mission_hydration/claim')
      .set(authHeader)
      .send({});
    expect(claimRes.status).toBe(200);
    expect(claimRes.body.coinReward).toBe(40);
    expect(claimRes.body.user.coins).toBe(90);

    // 4. Day rollover when target met -> streakDays = 1
    const rollover1 = await request(app)
      .post('/api/habits/rollover')
      .set(authHeader)
      .send({});
    expect(rollover1.status).toBe(200);
    expect(rollover1.body.targetMet).toBe(true);
    expect(rollover1.body.user.streakDays).toBe(1);

    // 5. Day rollover when targets missed & freeze available -> consumes 1 freeze
    const rollover2 = await request(app)
      .post('/api/habits/rollover')
      .set(authHeader)
      .send({});
    expect(rollover2.status).toBe(200);
    expect(rollover2.body.usedFreeze).toBe(true);
    expect(rollover2.body.user.streakDays).toBe(1);
    expect(rollover2.body.user.streakFreezeCount).toBe(0);

    // 6. Day rollover when targets missed & freeze empty -> resets streak to 0
    const rollover3 = await request(app)
      .post('/api/habits/rollover')
      .set(authHeader)
      .send({});
    expect(rollover3.status).toBe(200);
    expect(rollover3.body.streakReset).toBe(true);
    expect(rollover3.body.user.streakDays).toBe(0);
  });

  it('handles login, offline batch sync idempotently, and squad leaderboard/feed', async () => {
    const store = new InMemoryStore(true);
    const app = createApp(store, false);

    // Rejects invalid password
    const badLogin = await request(app).post('/api/auth/login').send({
      email: 'raka.pratama@velo.id',
      password: 'wrong',
    });
    expect(badLogin.status).toBe(401);

    // Logs in demo user
    const loginRes = await request(app).post('/api/auth/login').send({
      email: 'raka.pratama@velo.id',
      password: 'password123',
    });
    expect(loginRes.status).toBe(200);
    const authHeader = { Authorization: `Bearer ${loginRes.body.token}` };

    // Batch sync offline workout
    const syncPayload = {
      activities: [
        {
          id: 'offline-sync-1',
          sportType: 'run',
          title: 'Lari Offline Pagi',
          notes: 'Disinkronkan otomatis',
          startedAt: new Date().toISOString(),
          durationSeconds: 1200,
          distanceKm: 3.5,
          calories: 240,
          routePoints: [
            { lat: -6.21, lng: 106.82 },
            { lat: -6.215, lng: 106.825 },
          ],
        },
      ],
    };

    const syncRes1 = await request(app)
      .post('/api/activities/sync')
      .set(authHeader)
      .send(syncPayload);
    expect(syncRes1.status).toBe(200);
    expect(syncRes1.body.syncedCount).toBe(1);

    // Idempotent second sync does not duplicate
    const syncRes2 = await request(app)
      .post('/api/activities/sync')
      .set(authHeader)
      .send(syncPayload);
    expect(syncRes2.status).toBe(200);

    const listRes = await request(app)
      .get('/api/activities?sportType=run')
      .set(authHeader);
    expect(listRes.status).toBe(200);
    expect(
      (listRes.body.activities as Array<{ id: string }>).filter(
        (a) => a.id === 'offline-sync-1',
      ).length,
    ).toBe(1);

    // Squad includes new activity in feed & points
    const squadRes = await request(app).get('/api/squads/me').set(authHeader);
    expect(squadRes.status).toBe(200);
    expect(squadRes.body.squad.inviteCode).toBe('VELO-2026');
    expect(
      (squadRes.body.squad.feed as Array<{ activityId: string }>).some(
        (f) => f.activityId === 'offline-sync-1',
      ),
    ).toBe(true);
  });

  it('returns 401 SESSION_EXPIRED when token is missing or invalid', async () => {
    const store = new InMemoryStore(true);
    const app = createApp(store, false);

    const res = await request(app).get('/api/users/me');
    expect(res.status).toBe(401);
    expect(res.body.code).toBe('SESSION_EXPIRED');
  });
});

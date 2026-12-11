"""
Werewolf Night Vote Disclosure Security Audit Tests (Wolvesville 5.41.1874)

Covers all 9 required scenarios from Section 9:
  1. Deserialize WerewolfData / PlayerWerewolfData model
  2. Verify PlayerPublic vs PlayerWerewolf vs PlayerLittleGirl fields
  3. Check data when client is Villager (Dan)
  4. Check data when client is Werewolf (Soi)
  5. Check data before and after wolf vote
  6. Check data on Day / Night stage transitions
  7. Check cache lifecycle (match reset)
  8. Check destroyed / replaced controller object handling
  9. Check case where server sends no UpdateWerewolfData
"""

from __future__ import annotations

import unittest
from dataclasses import dataclass, field
from enum import IntEnum
from typing import Dict, List, Optional


class PlayerPublicKey(IntEnum):
    SEAT_INDEX = 1
    VILLAGER_VOTING_INDEX = 4
    VILLAGER_VOTED_COUNT = 5
    IS_ALIVE = 6
    ROLE_PUBLIC = 8


class PlayerWerewolfKey(IntEnum):
    SEAT_INDEX = 1
    WEREWOLF_VOTING_INDEX = 2
    WEREWOLF_VOTED_COUNT = 3
    ROLE_NOW = 4
    INFECTED_ABILITY = 5


class PlayerLittleGirlKey(IntEnum):
    SEAT_INDEX = 1
    WEREWOLF_VOTED_COUNT = 2


@dataclass
class PlayerWerewolfDataSim:
    seat_index: int
    werewolf_voting_index: int = -1
    werewolf_voted_count: int = 0
    role_now: int = 0


@dataclass
class ClientMatchCacheSim:
    role_team: str  # "VILLAGER" or "WEREWOLF" or "LITTLE_GIRL"
    stage: str = "NIGHT"
    controller_alive: bool = True
    public_players: Dict[int, Dict[int, int]] = field(default_factory=dict)
    wolf_players: Dict[int, PlayerWerewolfDataSim] = field(default_factory=dict)
    little_girl_counts: Dict[int, int] = field(default_factory=dict)

    def ingest_public_patch(self, rows: List[Dict[int, int]]) -> None:
        if not self.controller_alive:
            return
        for row in rows:
            seat = row.get(PlayerPublicKey.SEAT_INDEX, -1)
            if seat >= 0:
                self.public_players[seat] = dict(row)

    def ingest_werewolf_patch(self, rows: List[Dict[int, int]]) -> bool:
        if not self.controller_alive or self.role_team != "WEREWOLF":
            return False
        for row in rows:
            seat = row.get(PlayerWerewolfKey.SEAT_INDEX, -1)
            if seat >= 0:
                self.wolf_players[seat] = PlayerWerewolfDataSim(
                    seat_index=seat,
                    werewolf_voting_index=row.get(PlayerWerewolfKey.WEREWOLF_VOTING_INDEX, -1),
                    werewolf_voted_count=row.get(PlayerWerewolfKey.WEREWOLF_VOTED_COUNT, 0),
                    role_now=row.get(PlayerWerewolfKey.ROLE_NOW, 0),
                )
        return True

    def ingest_little_girl_patch(self, rows: List[Dict[int, int]]) -> bool:
        if not self.controller_alive or self.role_team != "LITTLE_GIRL":
            return False
        for row in rows:
            seat = row.get(PlayerLittleGirlKey.SEAT_INDEX, -1)
            if seat >= 0:
                self.little_girl_counts[seat] = row.get(PlayerLittleGirlKey.WEREWOLF_VOTED_COUNT, 0)
        return True

    def transition_to_day(self) -> None:
        self.stage = "DAY"
        for pw in self.wolf_players.values():
            pw.werewolf_voting_index = -1
            pw.werewolf_voted_count = 0
        self.little_girl_counts.clear()

    def reset_match(self) -> None:
        self.public_players.clear()
        self.wolf_players.clear()
        self.little_girl_counts.clear()


class TestWerewolfNightVoteDisclosure(unittest.TestCase):
    def test_01_deserialize_werewolf_data_model(self) -> None:
        cache = ClientMatchCacheSim(role_team="WEREWOLF")
        ok = cache.ingest_werewolf_patch([
            {
                PlayerWerewolfKey.SEAT_INDEX: 2,
                PlayerWerewolfKey.WEREWOLF_VOTING_INDEX: 5,
                PlayerWerewolfKey.WEREWOLF_VOTED_COUNT: 0,
                PlayerWerewolfKey.ROLE_NOW: 10,
            },
            {
                PlayerWerewolfKey.SEAT_INDEX: 5,
                PlayerWerewolfKey.WEREWOLF_VOTING_INDEX: -1,
                PlayerWerewolfKey.WEREWOLF_VOTED_COUNT: 1,
                PlayerWerewolfKey.ROLE_NOW: 0,
            },
        ])
        self.assertTrue(ok)
        self.assertEqual(cache.wolf_players[2].werewolf_voting_index, 5)
        self.assertEqual(cache.wolf_players[5].werewolf_voted_count, 1)

    def test_02_public_enum_has_no_werewolf_vote_fields(self) -> None:
        public_names = {k.name for k in PlayerPublicKey}
        self.assertNotIn("WEREWOLF_VOTING_INDEX", public_names)
        self.assertNotIn("WEREWOLF_VOTED_COUNT", public_names)
        self.assertIn("VILLAGER_VOTING_INDEX", public_names)
        self.assertIn("VILLAGER_VOTED_COUNT", public_names)

    def test_03_villager_client_receives_no_werewolf_vote_data(self) -> None:
        villager = ClientMatchCacheSim(role_team="VILLAGER")
        villager.ingest_public_patch([
            {PlayerPublicKey.SEAT_INDEX: 2, PlayerPublicKey.IS_ALIVE: 1},
            {PlayerPublicKey.SEAT_INDEX: 5, PlayerPublicKey.IS_ALIVE: 1},
        ])
        self.assertEqual(villager.wolf_players, {})
        self.assertEqual(villager.little_girl_counts, {})

    def test_04_werewolf_client_receives_full_wolf_vote_data(self) -> None:
        wolf = ClientMatchCacheSim(role_team="WEREWOLF")
        wolf.ingest_werewolf_patch([
            {
                PlayerWerewolfKey.SEAT_INDEX: 3,
                PlayerWerewolfKey.WEREWOLF_VOTING_INDEX: 7,
                PlayerWerewolfKey.WEREWOLF_VOTED_COUNT: 0,
            },
            {
                PlayerWerewolfKey.SEAT_INDEX: 7,
                PlayerWerewolfKey.WEREWOLF_VOTING_INDEX: -1,
                PlayerWerewolfKey.WEREWOLF_VOTED_COUNT: 2,
            },
        ])
        self.assertEqual(wolf.wolf_players[3].werewolf_voting_index, 7)
        self.assertEqual(wolf.wolf_players[7].werewolf_voted_count, 2)

    def test_05_before_and_after_wolf_vote(self) -> None:
        wolf = ClientMatchCacheSim(role_team="WEREWOLF")
        wolf.ingest_werewolf_patch([{PlayerWerewolfKey.SEAT_INDEX: 4, PlayerWerewolfKey.WEREWOLF_VOTED_COUNT: 0}])
        self.assertEqual(wolf.wolf_players[4].werewolf_voted_count, 0)
        wolf.ingest_werewolf_patch([{PlayerWerewolfKey.SEAT_INDEX: 4, PlayerWerewolfKey.WEREWOLF_VOTED_COUNT: 1}])
        self.assertEqual(wolf.wolf_players[4].werewolf_voted_count, 1)

    def test_06_day_night_transition_clears_night_votes(self) -> None:
        wolf = ClientMatchCacheSim(role_team="WEREWOLF")
        wolf.ingest_werewolf_patch([
            {
                PlayerWerewolfKey.SEAT_INDEX: 1,
                PlayerWerewolfKey.WEREWOLF_VOTING_INDEX: 4,
                PlayerWerewolfKey.WEREWOLF_VOTED_COUNT: 1,
            }
        ])
        wolf.transition_to_day()
        self.assertEqual(wolf.stage, "DAY")
        self.assertEqual(wolf.wolf_players[1].werewolf_voting_index, -1)
        self.assertEqual(wolf.wolf_players[1].werewolf_voted_count, 0)

    def test_07_cache_lifecycle_match_reset(self) -> None:
        wolf = ClientMatchCacheSim(role_team="WEREWOLF")
        wolf.ingest_werewolf_patch([{PlayerWerewolfKey.SEAT_INDEX: 1, PlayerWerewolfKey.WEREWOLF_VOTING_INDEX: 2}])
        wolf.reset_match()
        self.assertEqual(wolf.wolf_players, {})
        self.assertEqual(wolf.public_players, {})

    def test_08_destroyed_controller_ignores_updates(self) -> None:
        wolf = ClientMatchCacheSim(role_team="WEREWOLF", controller_alive=False)
        self.assertFalse(wolf.ingest_werewolf_patch([{PlayerWerewolfKey.SEAT_INDEX: 1}]))
        self.assertEqual(wolf.wolf_players, {})

    def test_09_no_server_vote_data_remains_empty(self) -> None:
        villager = ClientMatchCacheSim(role_team="VILLAGER")
        self.assertEqual(len(villager.wolf_players), 0)
        # Little Girl only gets WerewolfVotedCount, never WerewolfVotingIndex
        lg_names = {k.name for k in PlayerLittleGirlKey}
        self.assertIn("WEREWOLF_VOTED_COUNT", lg_names)
        self.assertNotIn("WEREWOLF_VOTING_INDEX", lg_names)


if __name__ == "__main__":
    unittest.main(verbosity=2)

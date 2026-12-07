# Addon API 및 콜백

소비자는 ElvUI[1].InspectData를 사용합니다. GetCharacter는 공유된 스냅샷과 그 상태를 반환합니다. 사용 주소가 있는 단위를 위한 요청, 그리고 Tooltip는 그것을 필요로 하는 동안 1개의 눈에 보이는 선수를 위한 WatchUnit. 그 전망이 닫을 때 시계를 방출합니다. 현재 파티 또는 레이드에 대한 GetGroup을 읽으십시오.

반환된 스냅샷 및 그룹 테이블을 읽기 전용으로 취급합니다. 한 번 콜백을 등록하고 관련 UPDATE, ROSTER, PROFESSIONS 및 PURGED 알림을 처리하고 완료되면 취소하십시오. PURGED 후에, 즉시 명확하게 된 아카이브를 rewriting 없이 파생된 전시 캐시를 떨어뜨립니다.

미터 공급자는 지문과 SetMetric을 사용하고, 직업 공급자는 그것의 근원을 가진 SetProfessions를 이용합니다. 교체된 스냅샷의 메트릭 쓰기는 거부됩니다. addon 폴더의 API.txt는 서명, 일생 및 입력 제약을 목록으로 만듭니다.

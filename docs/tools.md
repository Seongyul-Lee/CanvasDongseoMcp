# 도구 목록

> **이용 조건**: 이 프로그램은 공개 소스가 아니다. 개인적 사용만 허용되고, 실행 파일의 역공학·디컴파일·리버스 엔지니어링·수정·재배포는 금지된다(AI 도우미에게 시키는 것 포함). [이용 조건](../LICENSE) · [고지](../NOTICE.md)

AI 도우미가 쓰는 도구를 구역별로 정리했다. 도구를 직접 부를 일은 거의 없고, 대화로 부탁하면 AI가 알맞은 도구를 고른다. 이 문서는 "무엇이 되는지"를 확인할 때 본다.

- **굵은 글씨**는 학교 시스템(에브리타임은 그 서비스)에 무언가를 쓰거나 바꾸는 도구다. 도구 설명이 `[쓰기]`로 시작하고, 사용자가 대화에서 그 일을 시켰을 때만 실행한다.
- 응답은 학교 시스템이 준 그대로다. 서버는 내용을 요약하거나 계산하지 않는다.
- 학번은 도구에 넣는 값이 아니다. 서버가 로그인한 세션에서 가져온다.

## 기본

| 도구 | 하는 일 |
|---|---|
| `user_profile` | 학번·이름·학과·학적, 이번 학기 수강 과목 |
| `login`, `session_status`, `logout` | Canvas 로그인(OTP), 로그인 상태 확인, 로그아웃 |
| `license` | 이용 조건 전문 보기 |
| `otp_secret_from_qr` | OTP 앱의 내보내기 QR에서 비밀키 꺼내기([OTP 자동 로그인 설정](claude-cloud.md#4-otp-입력-없이-자동-로그인-설정하기-선택)) |

## 구역별 도구

| 구역 | 도구 | 로그인 |
|---|---|---|
| Canvas(e-Class) | `canvas_get`, `canvas_graphql`, **`canvas_personal_write`** | OTP 필요(`login`) |
| LearningX | `learningx_get`, **`learningx_write`** | OTP 필요(`login`) |
| 스마트출결 | `smart_attendance_records`, `smart_attendance_seats` | OTP 필요(`login`) |
| 강의 자료 원본 | `commons_content`, `commons_download` | 없음 |
| 학교·학과 공지 | `notice_boards`, `notice_list`, `notice_detail`, `notice_attachment` | 없음 |
| 학사일정 | `academic_calendar` | 없음 |
| 학생지원시스템 | `portal_menus`, `portal_screen`, `portal_query`, `portal_favorite`, **`portal_write`** | 자동 |
| 민석도서관(조회) | `library_search`, `library_detail`, `library_holdings`, `library_api`, `library_public`, `library_my`, `library_study_slots`, `library_wish_search` | 검색·공개 화면은 없음, 내 도서관은 자동 |
| 민석도서관(쓰기) | **`library_extend`**, **`library_reserve`**, **`library_priority_reserve`**, **`library_cancel_reservation`**, **`library_study_reserve`**, **`library_study_delete`**, **`library_wish_request`**, **`library_bookmark_add`**, **`library_wishlist_remove`**, **`library_review_save`**, **`library_review_delete`**, **`library_qna_post`** | 자동 |
| 학술DB | `dbpia_search`, `dbpia_download`, `kiss_search`, `kiss_download`, `scholar_search`, `scholar_download`, `earticle_search`, `earticle_download`, `riss_search`, `riss_fulltext`, `ebsco_search` | 자동(도서관 프록시로 기관 인증) |
| 카피킬러(조회) | `copykiller_list`, `copykiller_result`, `copykiller_files`, `copykiller_certificate`, `copykiller_cross_check_list`, `copykiller_app` | 자동(도서관 로그인) |
| 카피킬러(쓰기) | **`copykiller_check`**, **`copykiller_recheck`**, **`copykiller_delete`**, **`copykiller_delete_file`**, **`copykiller_visual_check`**, **`copykiller_citation_check`**, **`copykiller_app_delete`** | 자동(도서관 로그인) |
| MYDEX | `mydex_menus`, `mydex_screen`, `mydex_query`, `mydex_board_list`, `mydex_board_post`, **`mydex_program_apply`**, **`mydex_program_cancel`** | 자동 |
| CBT 시험 | `cbt_page`, **`cbt_apply`**, **`cbt_cancel`** | 자동(`CBT_ID`·`CBT_PASSWORD`) |
| 에브리타임 | `everytime_api`, `everytime_page`, `everytime_bookstore`, **`everytime_write`**, **`everytime_attach`** | 브라우저에서 얻은 쿠키(`EVERYTIME_ETSID`) |

"자동"은 2차 인증이 없어서 서버가 학번·비밀번호로 알아서 로그인한다는 뜻이다.

## 구역별로 알아 둘 것

- **Canvas·LearningX**: `canvas_get`·`learningx_get`은 정해 둔 조회 주소만 받는다. 쓰기는 본인 기록(북마크, 플래너, 개인 설정 등)에 한정했고, 과제 파일 올리기와 퀴즈 응시는 없다.
- **학생지원시스템**: `portal_menus`로 화면을 찾고, `portal_screen`으로 그 화면의 조회 항목을 본 뒤, `portal_query`로 조회한다. `portal_write`는 서버가 허용한 화면·서비스만 보낸다.
- **도서관**: 보관함에 넣은 책은 관심 도서 목록(`library_my`의 `wishlist`)에 나타나고 `library_wishlist_remove`로 뺀다. 개인열람실은 신청 상태 조회(`library_my`의 `reading_room`)만 되고 신청은 아직 없다.
- **학술DB**: 검색 한 쪽, 논문 한 편씩만 다룬다(학교 구독 계약상 자동·대량 수집 금지). RISS는 원문을 직접 주지 않고 제공처 주소를 돌려준다. EBSCOhost는 검색만 된다.
- **카피킬러**: `copykiller_app`은 표·이미지 검사, 가짜 출처 검사, 글쓰기 검증의 내 기록을 읽는다. 글쓰기 검증에 쓰는 기능은 없다(이 서비스는 직접 글을 쓴 과정을 기록해 증명하는 것이라, 프로그램이 대신 보내면 안 된다).
- **CBT 시험**: 신청·취소·조회만 한다. 시험 응시 화면은 열지 않는다.
- **에브리타임**: 학교 밖 서비스다. 다른 사람이 쓴 글과 댓글이 응답에 들어온다.

## 쓰기 도구의 검증 상태

쓰기 도구는 실제로 보내 본 것과, 화면의 요청 형식만 보고 만든 것이 섞여 있다. 아래는 2026-12-01 기준이다.

| 상태 | 도구 |
|---|---|
| 실제로 확인함 | `portal_favorite`(즐겨찾기), `library_bookmark_add`, `library_wishlist_remove`, `copykiller_check`, `copykiller_recheck`, `copykiller_delete`, `copykiller_visual_check`, `copykiller_citation_check`, `copykiller_app_delete`, `cbt_apply`, `canvas_personal_write`의 북마크·플래너 완료 표시 |
| 보내 보지 않음 | `canvas_personal_write`의 나머지, `learningx_write`, `portal_write`, `library_review_save`, `library_review_delete`, `library_qna_post`, `copykiller_delete_file`, `cbt_cancel`, `everytime_write`, `everytime_attach` |

이 표에 없는 쓰기 도구(도서관 대출 연장·예약·스터디룸·희망도서 신청, MYDEX 프로그램 신청·취소)는 개발 과정에서 실제로 확인한 것이다.

보내 보지 않은 도구는 형식이 틀려 실패할 수 있다. 처음 쓸 때는 결과를 학교 화면에서 확인하고, 실패하면 같은 요청을 되풀이하지 않는다.

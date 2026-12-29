# Deep-dive: high-risk functions (outlines)

Generated with `reverse-engineering/tools/outline.py` from blutter output. Each outline lists calls, strings and branches in execution order. Branch lines are raw asm, shown for control-flow shape.


## payment: verifyPayment
`asm/elixir/features/payment/presentation/controllers/payment_controller.dart` :: `verifyPayment`

```text
BRANCH //     0xae22cc: b.ls            #0xae28f4
CALL    InitAsyncStub
BRANCH // 0xae22e8: b.ne            #0xae23a4
REF    [package:elixir/main.dart] ::logger
BRANCH //     0xae22fc: b.ne            #0xae2308
CALL    InitLateFinalStaticFieldStub
STR    "No checkout ID found"
CALL   [package:logger/src/logger.dart] Logger::i
REF    [package:elixir/l10n/langue.dart] Langue::I
BRANCH //     0xae2338: b.ne            #0xae2348
CALL    InitLateFinalStaticFieldStub
BRANCH // 0xae2360: b.ne            #0xae2370
STR    "Aucun paiement en cours à vérifier."
STR    "لا يوجد دفع جارٍ للتحقّق منه."
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
REF    [package:elixir/main.dart] ::logger
BRANCH //     0xae23b4: b.ne            #0xae23c0
CALL    InitLateFinalStaticFieldStub
CALL    AllocateArrayStub
STR    "Verifying payment for checkout ID: "
CALL   [dart:core] _StringBase::_interpolate
CALL   [package:logger/src/logger.dart] Logger::i
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
STR    ""
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
BRANCH // 0xae2448: b.eq            #0xae28fc
CALL   [package:elixir/features/payment/data/payment_service.dart] PaymentService::checkStatus
CALL    AwaitStub
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
CALL   [package:elixir/features/payment/data/payment_service.dart] PaymentStatus::isPaid
BRANCH // 0xae2484: tbnz            w0, #4, #0xae2778
CALL    AllocateArrayStub
STR    "checkout_id"
STR    "amount"
BRANCH //     0xae24dc: b.eq            #0xae24e8
CALL    AllocateMintSharedWithoutFPURegsStub
BRANCH //     0xae24f4: tbz             w0, #0, #0xae2510
BRANCH //     0xae2508: b.eq            #0xae2510
CALL    ArrayWriteBarrierStub
STR    "pack"
STR    "ELIXIR PRO"
STR    "user_id"
REF    [package:get/get_core/src/get_main.dart] ::Get
BRANCH //     0xae2544: b.ne            #0xae2554
CALL    InitLateFinalStaticFieldStub
CALL   [package:get/get_instance/src/extension_instance.dart] ::Inst.find
BRANCH // 0xae2578: b.ne            #0xae2584
BRANCH // 0xae2590: b.ne            #0xae259c
STR    ""
BRANCH //     0xae25b8: tbz             w0, #0, #0xae25d4
BRANCH //     0xae25cc: b.eq            #0xae25d4
CALL    ArrayWriteBarrierStub
STR    "pharmacy_id"
CALL   [package:elixir/core/services/storage_service.dart] StorageService::getPharmacyId
BRANCH // 0xae25e8: b.ne            #0xae25f4
STR    ""
BRANCH //     0xae2610: tbz             w0, #0, #0xae262c
BRANCH //     0xae2624: b.eq            #0xae262c
CALL    ArrayWriteBarrierStub
STR    "user_email"
CALL   [package:get/get_instance/src/extension_instance.dart] ::Inst.find
BRANCH // 0xae2658: b.ne            #0xae2664
BRANCH // 0xae2670: b.ne            #0xae267c
STR    ""
BRANCH //     0xae2698: tbz             w0, #0, #0xae26b4
BRANCH //     0xae26ac: b.eq            #0xae26b4
CALL    ArrayWriteBarrierStub
STR    "user_fullname"
CALL   [package:get/get_instance/src/extension_instance.dart] ::Inst.find
BRANCH // 0xae26e0: b.ne            #0xae26ec
BRANCH // 0xae26f8: b.ne            #0xae2704
STR    ""
BRANCH //     0xae271c: tbz             w0, #0, #0xae2738
BRANCH //     0xae2730: b.eq            #0xae2738
CALL    ArrayWriteBarrierStub
CALL   [dart:core] Map::Map._fromLiteral
STR    "Subscribe"
CALL   [package:elixir/services/meta_events_service.dart] MetaEvents::customeEvent
CALL    AwaitStub
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
BRANCH //     0xae2798: tbz             w0, #0, #0xae27a4
BRANCH // 0xae27ac: b.ne            #0xae2844
CALL    AllocateArrayStub
STR    "payment check failed: "
STR    " ("
STR    ")"
CALL   [dart:core] _StringBase::_interpolate
CALL   [package:logger/src/logger.dart] Logger::w
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
REF    [package:elixir/l10n/langue.dart] Langue::I
BRANCH //     0xae2868: b.ne            #0xae2878
CALL    InitLateFinalStaticFieldStub
BRANCH // 0xae2890: b.ne            #0xae28a0
STR    "Impossible de vérifier votre paiement"
STR    "تعذّر التحقّق من الدفع"
STR    "payment check"
CALL   [package:elixir/core/errors/user_message.dart] ::texteErreur
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
CALL   [package:get/get_rx/src/rx_types/rx_types.dart] __RxImpl&RxNotifier&RxObjectMixin::value=
CALL    StackOverflowSharedWithoutFPURegsStub
CALL    NullCastErrorSharedWithoutFPURegsStub
```


## payment: checkStatus
`asm/elixir/features/payment/data/payment_service.dart` :: `checkStatus`

```text
BRANCH //     0xae2974: b.ls            #0xae2d64
CALL    InitAsyncStub
CALL    AllocateArrayStub
STR    "https://service-payment.elixir-dz.com/api/payment"
STR    "/status/"
CALL   [dart:core] _StringBase::_interpolate
CALL   [dart:core] Uri::parse
CALL    AllocateArrayStub
STR    "Accept"
STR    "application/json"
CALL   [dart:core] Map::Map._fromLiteral
CALL   [package:http/http.dart] ::get
CALL    AwaitStub
BRANCH // 0xae2a2c: b.ne            #0xae2cd4
REF    [package:elixir/main.dart] ::logger
BRANCH //     0xae2a40: b.ne            #0xae2a4c
CALL    InitLateFinalStaticFieldStub
CALL    AllocateArrayStub
STR    "Payment status: "
CALL   [package:http/src/response.dart] Response::body
BRANCH //     0xae2a80: tbz             w0, #0, #0xae2a9c
BRANCH //     0xae2a94: b.eq            #0xae2a9c
CALL    ArrayWriteBarrierStub
CALL   [dart:core] _StringBase::_interpolate
CALL   [package:logger/src/logger.dart] Logger::i
CALL   [package:http/src/response.dart] Response::body
CALL   [dart:convert] ::jsonDecode
CALL    IsType_Map<String, dynamic>_Stub
STR    "status"
BRANCH //     0xae2b1c: tbz             w0, #0, #0xae2b28
BRANCH // 0xae2b30: b.ls            #0xae2b44
CALL    IsType_String_Stub
STR    "amount"
BRANCH //     0xae2b78: tbz             w0, #0, #0xae2ba0
BRANCH // 0xae2b8c: b.ls            #0xae2ba0
CALL    IsType_num_Stub
BRANCH //     0xae2ba8: tbz             w0, #0, #0xae2bb4
STR    "currency"
BRANCH //     0xae2c08: tbz             w0, #0, #0xae2c14
BRANCH // 0xae2c1c: b.ls            #0xae2c30
CALL    IsType_String_Stub
STR    "created_at"
BRANCH //     0xae2c64: tbz             w0, #0, #0xae2c70
BRANCH // 0xae2c78: b.ls            #0xae2c8c
CALL    IsType_String_Stub
CALL   [dart:core] DateTime::parse
CALL    AllocatePaymentStatusStub -> PaymentStatus (size=0x1c)
BRANCH //     0xae2cb0: tbz             w0, #0, #0xae2cb8
REF    [package:elixir/l10n/langue.dart] Langue::I
BRANCH //     0xae2ce4: b.ne            #0xae2cf4
CALL    InitLateFinalStaticFieldStub
BRANCH // 0xae2d0c: b.ne            #0xae2d1c
STR    "Impossible de vérifier votre paiement pour le moment. Réessayez dans un instant."
STR    "تعذّر التحقّق من الدفع حاليًا. أعد المحاولة بعد لحظات."
CALL    AllocatePaymentExceptionStub -> PaymentException (size=0x10)
BRANCH //     0xae2d48: b.eq            #0xae2d54
CALL    AllocateMintSharedWithoutFPURegsStub
CALL    ThrowStub
CALL    StackOverflowSharedWithoutFPURegsStub
```


## payment: createCheckout
`asm/elixir/features/payment/data/payment_service.dart` :: `createCheckout`

```text
BRANCH //     0xe4c3d8: b.ls            #0xe4c6d8
CALL    InitAsyncStub
STR    "https://service-payment.elixir-dz.com/api/payment/create-checkout"
CALL   [dart:core] Uri::parse
CALL    AllocateArrayStub
STR    "Content-Type"
STR    "application/json"
STR    "Accept"
STR    "application/json"
CALL   [dart:core] Map::Map._fromLiteral
CALL    AllocateArrayStub
STR    "pharmacy_id"
CALL   [dart:core] Map::Map._fromLiteral
CALL   [dart:convert] ::jsonEncode
CALL   [package:http/http.dart] ::post
CALL    AwaitStub
BRANCH // 0xe4c4b8: b.ne            #0xe4c648
CALL   [package:http/src/response.dart] Response::body
CALL   [dart:convert] ::jsonDecode
CALL    IsType_Map<String, dynamic>_Stub
CALL    AllocateArrayStub
STR    "checkout_url"
STR    "checkout_url"
BRANCH //     0xe4c544: tbz             w0, #0, #0xe4c550
BRANCH // 0xe4c558: b.ls            #0xe4c56c
CALL    IsType_String_Stub
BRANCH //     0xe4c57c: tbz             w0, #0, #0xe4c598
BRANCH //     0xe4c590: b.eq            #0xe4c598
CALL    ArrayWriteBarrierStub
STR    "checkout_id"
STR    "checkout_id"
BRANCH //     0xe4c5dc: tbz             w0, #0, #0xe4c5e8
BRANCH // 0xe4c5f0: b.ls            #0xe4c604
CALL    IsType_String_Stub
BRANCH //     0xe4c614: tbz             w0, #0, #0xe4c630
BRANCH //     0xe4c628: b.eq            #0xe4c630
CALL    ArrayWriteBarrierStub
CALL   [dart:core] Map::Map._fromLiteral
REF    [package:elixir/l10n/langue.dart] Langue::I
BRANCH //     0xe4c658: b.ne            #0xe4c668
CALL    InitLateFinalStaticFieldStub
BRANCH // 0xe4c680: b.ne            #0xe4c690
STR    "Le paiement n\'a pas pu être préparé. Réessayez dans un instant."
STR    "تعذّر تحضير الدفع. أعد المحاولة بعد لحظات."
CALL    AllocatePaymentExceptionStub -> PaymentException (size=0x10)
BRANCH //     0xe4c6bc: b.eq            #0xe4c6c8
CALL    AllocateMintSharedWithoutFPURegsStub
CALL    ThrowStub
CALL    StackOverflowSharedWithoutFPURegsStub
```


## join: joinRequestCreate (client)
`asm/elixir/features/adhesion/adhesion_api.dart` :: `joinRequestCreate`

```text
BRANCH //     0xabbeb0: b.ls            #0xabbf54
CALL    InitAsyncStub
CALL    AllocateArrayStub
STR    "p_code"
CALL   [package:elixir/features/adhesion/adhesion_api.dart] AdhesionApi::cleanCode
BRANCH //     0xabbef0: tbz             w0, #0, #0xabbf0c
BRANCH //     0xabbf04: b.eq            #0xabbf0c
CALL    ArrayWriteBarrierStub
CALL   [dart:core] Map::Map._fromLiteral
STR    "join_request_create"
CALL   [package:elixir/features/adhesion/adhesion_api.dart] SupabaseAdhesionBackend::rpc
CALL    AwaitStub
CALL   [package:elixir/features/adhesion/adhesion_api.dart] AdhesionReply::AdhesionReply.from
CALL    StackOverflowSharedWithoutFPURegsStub
```


## join: joinRequestDecide (client)
`asm/elixir/features/adhesion/adhesion_api.dart` :: `joinRequestDecide`

```text
BRANCH //     0xc32c44: b.ls            #0xc32cec
CALL    InitAsyncStub
CALL    AllocateArrayStub
STR    "p_request"
STR    "p_accept"
STR    "p_rights"
BRANCH // 0xc32c94: tbnz            w1, #4, #0xc32ca0
CALL   [dart:core] Map::Map._fromLiteral
STR    "join_request_decide"
CALL   [package:elixir/features/adhesion/adhesion_api.dart] SupabaseAdhesionBackend::rpc
CALL    AwaitStub
CALL   [package:elixir/features/adhesion/adhesion_api.dart] AdhesionReply::AdhesionReply.from
CALL    StackOverflowSharedWithoutFPURegsStub
```


## join: ownershipTake (client)
`asm/elixir/features/adhesion/adhesion_api.dart` :: `ownershipTake`

```text
BRANCH //     0xabd00c: b.ls            #0xabd0b0
CALL    InitAsyncStub
CALL    AllocateArrayStub
STR    "p_code"
CALL   [package:elixir/features/adhesion/adhesion_api.dart] AdhesionApi::cleanCode
BRANCH //     0xabd04c: tbz             w0, #0, #0xabd068
BRANCH //     0xabd060: b.eq            #0xabd068
CALL    ArrayWriteBarrierStub
CALL   [dart:core] Map::Map._fromLiteral
STR    "ownership_take"
CALL   [package:elixir/features/adhesion/adhesion_api.dart] SupabaseAdhesionBackend::rpc
CALL    AwaitStub
CALL   [package:elixir/features/adhesion/adhesion_api.dart] AdhesionReply::AdhesionReply.from
CALL    StackOverflowSharedWithoutFPURegsStub
```


## join: _decide (screen, calls approve)
`asm/elixir/redesign/screens/members/join_request_screen.dart` :: `_decide`

```text
BRANCH //     0xc328c0: b.ls            #0xc32bd4
CALL    AllocateContextStub
CALL    InitAsyncStub
BRANCH // 0xc328fc: b.eq            #0xc32908
CALL    AllocateClosureStub
CALL   [package:flutter/src/widgets/framework.dart] State::setState
CALL   [package:elixir/features/adhesion/pairing_conflict_page.dart] _PairingConflictPageState::_api
BRANCH // 0xc32944: b.eq            #0xc32bdc
CALL   [package:elixir/redesign/screens/members/member_rules.dart] ::rightsToSave
CALL   [package:elixir/features/adhesion/adhesion_api.dart] AdhesionApi::joinRequestDecide
CALL    AwaitStub
BRANCH //     0xc329c8: tbz             w0, #0, #0xc329e4
BRANCH //     0xc329dc: b.eq            #0xc329e4
CALL    WriteBarrierWrappersStub
BRANCH // 0xc329f4: b.ne            #0xc32a00
BRANCH // 0xc32a08: tbnz            w4, #4, #0xc32aac
CALL   [package:flutter/src/widgets/navigator.dart] Navigator::of
CALL    AllocateJoinDecisionStub -> JoinDecision (size=0x10)
BRANCH // 0xc32a44: b.eq            #0xc32be0
CALL   [package:elixir/features/adhesion/adhesion_api.dart] JoinRequest::displayName
BRANCH //     0xc32a80: b.eq            #0xc32a88
CALL    WriteBarrierWrappersStub
CALL   [package:flutter/src/widgets/navigator.dart] NavigatorState::pop
STR    "not_pending"
BRANCH // 0xc32ad8: tbnz            w0, #4, #0xc32b70
BRANCH // 0xc32aec: b.eq            #0xc32be4
CALL   [package:flutter/src/widgets/navigator.dart] Navigator::of
CALL    AllocateJoinDecisionStub -> JoinDecision (size=0x10)
BRANCH // 0xc32b18: b.eq            #0xc32be8
CALL   [package:elixir/features/adhesion/adhesion_api.dart] JoinRequest::displayName
BRANCH //     0xc32b44: b.eq            #0xc32b4c
CALL    WriteBarrierWrappersStub
CALL   [package:flutter/src/widgets/navigator.dart] NavigatorState::pop
CALL    AllocateClosureStub
CALL   [package:flutter/src/widgets/framework.dart] State::setState
BRANCH // 0xc32ba4: b.ne            #0xc32bb0
CALL    AllocateClosureStub
CALL   [package:flutter/src/widgets/framework.dart] State::setState
CALL    StackOverflowSharedWithoutFPURegsStub
CALL    NullCastErrorSharedWithoutFPURegsStub
CALL    NullCastErrorSharedWithoutFPURegsStub
CALL    NullCastErrorSharedWithoutFPURegsStub
CALL    NullCastErrorSharedWithoutFPURegsStub
```


## storage: saveCurrentUser
`asm/elixir/core/services/storage_service.dart` :: `saveCurrentUser`

```text
BRANCH //     0x748ee4: b.ls            #0x748f38
CALL    InitAsyncStub
BRANCH // 0x748f00: b.eq            #0x748f40
CALL   [package:elixir/features/auth/data/models/user_model.dart] UserModel::toJsonString
STR    "current_user"
CALL   [package:shared_preferences/src/shared_preferences_legacy.dart] SharedPreferences::setString
CALL    AwaitStub
CALL    StackOverflowSharedWithoutFPURegsStub
CALL    LateInitializationErrorSharedWithoutFPURegsStub
```


## receipts: _send (notification receipts)
`asm/elixir/services/notification_receipts.dart` :: `_send`

```text
BRANCH //     0x7f3f30: b.ne            #0x7f3f54
BRANCH //     0x7f3f88: b.ne            #0x7f3fb0
BRANCH //     0x7f3fc0: b.ls            #0x7f4324
CALL    InitAsyncStub
CALL   [package:shared_preferences/src/shared_preferences_legacy.dart] SharedPreferences::getInstance
CALL    AwaitStub
STR    "notif_receipt_queue"
CALL   [package:shared_preferences/src/shared_preferences_legacy.dart] SharedPreferences::getStringList
BRANCH // 0x7f3ff4: b.ne            #0x7f3ffc
CALL    AllocateClosureStub
CALL   [dart:collection] ListBase::map
CALL   [dart:_compact_hash] __Set&_HashVMBase&SetMixin::whereType
CALL   [dart:core] _GrowableList::_GrowableList.of
CALL   [dart:core] _GrowableList::_GrowableList._ofGrowableList
CALL   [dart:core] _GrowableList::addAll
BRANCH // 0x7f4070: cbnz            w0, #0x7f4088
BRANCH // 0x7f407c: b.ne            #0x7f408c
STR    "fcm_token"
CALL   [package:shared_preferences/src/shared_preferences_legacy.dart] SharedPreferences::getString
CALL   [dart:core] Map::Map._fromLiteral
STR    "token"
CALL   [dart:core] _OneByteString::hashCode
STR    "token"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
CALL   [package:elixir/services/notification_receipts.dart] NotificationReceipts::_deviceInfo
CALL    AwaitStub
STR    "device"
CALL   [dart:core] _OneByteString::hashCode
STR    "device"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
STR    "events"
CALL   [dart:core] _OneByteString::hashCode
STR    "events"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
BRANCH // 0x7f4144: b.eq            #0x7f4170
STR    "health"
CALL   [dart:core] _OneByteString::hashCode
STR    "health"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
CALL    AllocateArrayStub
STR    "Content-Type"
STR    "application/json"
CALL   [dart:core] Map::Map._fromLiteral
CALL   [package:elixir/services/notification_receipts.dart] NotificationReceipts::_jwt
BRANCH // 0x7f41b4: b.eq            #0x7f420c
CALL    AllocateArrayStub
STR    "Bearer "
CALL   [dart:core] _StringBase::_interpolate
STR    "Authorization"
CALL   [dart:core] _OneByteString::hashCode
STR    "Authorization"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
STR    "https://controlino.elixir-dz.com/api/notifications/receipt"
CALL   [dart:core] Uri::parse
CALL   [dart:convert] ::jsonEncode
CALL   [package:http/http.dart] ::post
CALL   [dart:async] _Future::timeout
CALL    AwaitStub
BRANCH // 0x7f426c: b.lt            #0x7f42a0
BRANCH // 0x7f4274: b.ge            #0x7f42a0
STR    "notif_receipt_queue"
CALL   [package:shared_preferences/src/shared_preferences_legacy.dart] SharedPreferences::remove
CALL    AwaitStub
CALL   [dart:collection] ListBase::map
CALL   [dart:core] _GrowableList::_GrowableList.of
BRANCH // 0x7f42dc: b.le            #0x7f42fc
CALL   [dart:core] _GrowableList::sublist
STR    "notif_receipt_queue"
CALL   [package:shared_preferences/src/shared_preferences_legacy.dart] SharedPreferences::setStringList
CALL    AwaitStub
CALL    StackOverflowSharedWithoutFPURegsStub
```


## analytics: Usage._event
`asm/elixir/core/analytics/usage.dart` :: `_event`

```text
BRANCH //     0x6c4700: b.ne            #0x6c4724
BRANCH //     0x6c4754: b.ne            #0x6c4778
BRANCH //     0x6c4788: b.ls            #0x6c4964
CALL   [dart:core] Map::Map._fromLiteral
CALL   [dart:core] DateTime::DateTime.now
CALL   [dart:core] DateTime::toUtc
CALL   [dart:core] DateTime::toIso8601String
STR    "ts"
CALL   [dart:core] _OneByteString::hashCode
STR    "ts"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
STR    "sid"
CALL   [dart:core] _OneByteString::hashCode
STR    "sid"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
STR    "e"
BRANCH // 0x6c4858: b.eq            #0x6c4884
STR    "s"
CALL   [dart:core] _OneByteString::hashCode
STR    "s"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
BRANCH // 0x6c488c: b.eq            #0x6c48d4
BRANCH // 0x6c48a8: cbz             x1, #0x6c48d4
STR    "p"
CALL   [dart:core] _OneByteString::hashCode
STR    "p"
CALL   [dart:_compact_hash] __Map&_HashVMBase&MapMixin&_HashBase&_OperatorEqualsAndHashCode&_LinkedHashMapMixin::_set
BRANCH // 0x6c48f8: b.ne            #0x6c4904
CALL   [dart:core] _GrowableList::_growToNextCapacity
BRANCH //     0x6c4930: tbz             w0, #0, #0x6c494c
BRANCH //     0x6c4944: b.eq            #0x6c494c
CALL    ArrayWriteBarrierStub
CALL   [package:elixir/core/analytics/usage.dart] Usage::_afterAdd
RET
RET
CALL    StackOverflowSharedWithoutFPURegsStub
```

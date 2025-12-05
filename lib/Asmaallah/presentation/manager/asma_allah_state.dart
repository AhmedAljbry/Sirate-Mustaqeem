part of 'asma_allah_bloc.dart';

class AsmaAllahState extends Equatable {
  final List<AsmaAllah> asmaAllah;
  final RequestState asmaAllahState;
  final String asmaAllahMessage;

  final List<QuranDua> quranDua;
  final RequestState quranDuaState;
  final String quranDuaMessage;

  final List<Tasbih> tasbih;
  final RequestState tasbihState;
  final String tasbihMessage;

  final Tasbih? incrementTasbih;
  final RequestState incrementTasbihState;
  final String incrementTasbihMessage;

  const AsmaAllahState({
    this.asmaAllah = const [],
    this.asmaAllahState = RequestState.loading,
    this.asmaAllahMessage = '',
    this.quranDua = const [],
    this.quranDuaState = RequestState.loading,
    this.quranDuaMessage = '',
    this.tasbih = const [],
    this.tasbihState = RequestState.loading,
    this.tasbihMessage = '',
    this.incrementTasbih,
    this.incrementTasbihState = RequestState.loading,
    this.incrementTasbihMessage = '',
  });

  AsmaAllahState copyWith({
    List<AsmaAllah>? asmaAllah,
    RequestState? asmaAllahState,
    String? asmaAllahMessage,
    List<QuranDua>? quranDua,
    RequestState? quranDuaState,
    String? quranDuaMessage,
    List<Tasbih>? tasbih,
    RequestState? tasbihState,
    String? tasbihMessage,
    Tasbih? incrementTasbih, // ✅ هنا صححنا النوع
    RequestState? incrementTasbihState,
    String? incrementTasbihMessage,
  }) {
    return AsmaAllahState(
      asmaAllah: asmaAllah ?? this.asmaAllah,
      asmaAllahState: asmaAllahState ?? this.asmaAllahState,
      asmaAllahMessage: asmaAllahMessage ?? this.asmaAllahMessage,
      quranDua: quranDua ?? this.quranDua,
      quranDuaState: quranDuaState ?? this.quranDuaState,
      quranDuaMessage: quranDuaMessage ?? this.quranDuaMessage,
      tasbih: tasbih ?? this.tasbih,
      tasbihState: tasbihState ?? this.tasbihState,
      tasbihMessage: tasbihMessage ?? this.tasbihMessage,
      incrementTasbih: incrementTasbih ?? this.incrementTasbih,
      incrementTasbihState: incrementTasbihState ?? this.incrementTasbihState,
      incrementTasbihMessage: incrementTasbihMessage ?? this.incrementTasbihMessage,
    );
  }

  @override
  List<Object?> get props => [
    asmaAllah,
    asmaAllahState,
    asmaAllahMessage,
    quranDua,
    quranDuaState,
    quranDuaMessage,
    tasbih,
    tasbihState,
    tasbihMessage,
    incrementTasbih,
    incrementTasbihState,
    incrementTasbihMessage,
  ];
}

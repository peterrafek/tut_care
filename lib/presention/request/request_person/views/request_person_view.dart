import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart' show MapController;
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/optional_text.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/map/map_tile_source.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../home/views/back_to_home.dart';
import '../views_model/request_person_cubit.dart';
import '../views_model/request_person_intent.dart';
import '../views_model/request_person_state.dart';
import 'request_map.dart';
import 'request_person_cards.dart';

/// C20 · Request a person.
///
/// The client describes what they need (typing or speaking), confirms where
/// (typing, speaking or using their current location), sets their offer and
/// sends the request. The first request continues to C08 · Location
/// permission, later ones go straight to C23 · Your request.
class RequestPersonView extends StatelessWidget {
  const RequestPersonView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RequestPersonCubit>(
      create: (_) => getIt<RequestPersonCubit>(),
      child: const _RequestPersonScreen(),
    );
  }
}

class _RequestPersonScreen extends StatefulWidget {
  const _RequestPersonScreen();

  @override
  State<_RequestPersonScreen> createState() => _RequestPersonScreenState();
}

class _RequestPersonScreenState extends State<_RequestPersonScreen> {
  final TextEditingController _description = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final FocusNode _addressFocus = FocusNode();
  final MapController _mapController = MapController();
  final MapTileSource _tileSource = getIt<MapTileSource>();

  LatLng _mapCenter = RequestMap.defaultCenter;

  @override
  void dispose() {
    _description.dispose();
    _address.dispose();
    _addressFocus.dispose();
    _mapController.dispose();
    super.dispose();
  }

  RequestPersonCubit get _cubit => context.read<RequestPersonCubit>();

  void _toggleSpeech(SpeechTarget target) {
    // An old message about an earlier attempt would only confuse.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final controller =
        target == SpeechTarget.description ? _description : _address;
    _cubit.doIntent(
      intent: ToggleSpeechIntent(
        target: target,
        currentText: controller.text,
        languageCode: context.locale.languageCode,
      ),
    );
  }

  void _setText(TextEditingController controller, String text) {
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _onEffect(BuildContext context, RequestPersonState state) {
    switch (state.effect) {
      case SpeechTextEffect(:final target, :final text):
        _setText(
          target == SpeechTarget.description ? _description : _address,
          text,
        );
      case AddressFoundEffect(
          :final address,
          :final latitude,
          :final longitude
        ):
        _setText(_address, address);
        _mapCenter = LatLng(latitude, longitude);
        _mapController.move(_mapCenter, 16);
      case MessageEffect(:final message):
        _showMessage(context, message);
      case OpenRouteEffect(:final routeName):
        _open(routeName);
      case null:
        break;
    }
  }

  Future<void> _open(String routeName) async {
    // "Type an address instead" on C08 returns here with `true`.
    final typeAddress = await Navigator.of(context).pushNamed(routeName);
    if (typeAddress == true && mounted) _addressFocus.requestFocus();
  }

  void _showMessage(BuildContext context, RequestPersonMessage message) {
    final (text, settings) = switch (message) {
      RequestPersonMessage.micPermissionDenied => (
          LocaleKeys.requestPersonMicPermissionDenied,
          SettingsKind.app,
        ),
      RequestPersonMessage.speechUnavailable => (
          LocaleKeys.requestPersonSpeechUnavailable,
          null,
        ),
      RequestPersonMessage.speechLanguageUnavailable => (
          LocaleKeys.requestPersonSpeechLanguageUnavailable,
          null,
        ),
      RequestPersonMessage.speechNoMatch => (
          LocaleKeys.requestPersonSpeechNoMatch,
          null,
        ),
      RequestPersonMessage.speechError => (
          LocaleKeys.requestPersonSpeechError,
          null,
        ),
      RequestPersonMessage.locationServiceDisabled => (
          LocaleKeys.requestPersonLocationServiceDisabled,
          SettingsKind.location,
        ),
      RequestPersonMessage.locationPermissionDenied => (
          LocaleKeys.requestPersonLocationPermissionDenied,
          null,
        ),
      RequestPersonMessage.locationPermissionDeniedForever => (
          LocaleKeys.requestPersonLocationPermissionDeniedForever,
          SettingsKind.app,
        ),
      RequestPersonMessage.locationAddressNotFound => (
          LocaleKeys.requestPersonLocationAddressNotFound,
          null,
        ),
      RequestPersonMessage.locationError => (
          LocaleKeys.requestPersonLocationError,
          null,
        ),
    };
    final cubit = _cubit;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text.tr()),
          action: settings == null
              ? null
              : SnackBarAction(
                  label: LocaleKeys.requestPersonSettings.tr(),
                  onPressed: () =>
                      cubit.doIntent(intent: OpenSettingsIntent(settings)),
                ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final title = LocaleKeys.requestPersonTitle.tr();

    // The design pins the button below the content. With the keyboard open
    // it scrolls with the content instead, so the fields stay in view.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return BlocConsumer<RequestPersonCubit, RequestPersonState>(
      listenWhen: (previous, current) =>
          current.effect != null && !identical(previous.effect, current.effect),
      listener: _onEffect,
      builder: (context, state) {
        final price = LocaleKeys.requestPersonPrice.tr(
          args: [context.localDigits('${state.price}')],
        );
        // Off until the request says something.
        final sendButton = ListenableBuilder(
          listenable: _description,
          builder: (context, _) => TcButton(
            label: LocaleKeys.requestPersonSendRequest.tr(args: [price]),
            onPressed: _description.text.trim().isEmpty
                ? null
                : () => _cubit.doIntent(intent: SendRequestIntent()),
          ),
        );
        final listeningLabel = LocaleKeys.requestPersonListening.tr();

        return TcSystemUiRegion(
          child: Scaffold(
            backgroundColor: colors.bgCanvas,
            body: Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        TcAppBar(
                          title: LocaleKeys.requestPersonAppBarTitle.tr(),
                          titleStyle: RequestPersonStyles.appBarTitle(context),
                          // Back goes Home, however C20 was opened.
                          onBack: () => backToHome(context),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              TcSpacing.s24 * scale,
                              TcSpacing.s16 * scale,
                              TcSpacing.s24 * scale,
                              TcSpacing.s24 * scale,
                            ),
                            child: TcContentWidth(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: TcSpacing.s16 * scale,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: TcWholeWords(
                                      child: Text(
                                        title,
                                        style: RequestPersonStyles.heading(
                                          context,
                                        ).copyWith(color: colors.textPrimary),
                                      ),
                                    ),
                                  ),
                                  RequestDescriptionCard(
                                    controller: _description,
                                    semanticLabel: title,
                                    hint: LocaleKeys
                                        .requestPersonDescriptionSample
                                        .tr(),
                                    speakLabel: state.isListeningToDescription
                                        ? listeningLabel
                                        : LocaleKeys.requestPersonSpeak.tr(),
                                    onSpeak: () =>
                                        _toggleSpeech(SpeechTarget.description),
                                  ),
                                  RequestWhereCard(
                                    title:
                                        LocaleKeys.requestPersonWhereTitle.tr(),
                                    location: textWithOptional(
                                      LocaleKeys.requestPersonWhereLocation,
                                      state.area,
                                    ),
                                    mapController: _mapController,
                                    tileSource: _tileSource,
                                    mapCenter: _mapCenter,
                                    addressController: _address,
                                    addressFocus: _addressFocus,
                                    fieldLabel: LocaleKeys
                                        .requestPersonChangeLocation
                                        .tr(),
                                    fieldHint: LocaleKeys
                                        .requestPersonAddressHint
                                        .tr(),
                                    listeningLabel: listeningLabel,
                                    stopVoiceInputLabel: LocaleKeys
                                        .requestPersonStopVoiceInput
                                        .tr(),
                                    addressListening:
                                        state.isListeningToAddress,
                                    currentLocationLabel: state.locating
                                        ? LocaleKeys
                                            .requestPersonFindingLocation
                                            .tr()
                                        : LocaleKeys
                                            .requestPersonUseCurrentLocation
                                            .tr(),
                                    onVoiceInput: () =>
                                        _toggleSpeech(SpeechTarget.address),
                                    onUseCurrentLocation: state.locating
                                        ? null
                                        : () {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).hideCurrentSnackBar();
                                            _cubit.doIntent(
                                              intent: UseCurrentLocationIntent(
                                                languageCode:
                                                    context.locale.languageCode,
                                              ),
                                            );
                                          },
                                  ),
                                  RequestPriceCard(
                                    price: price,
                                    caption: LocaleKeys
                                        .requestPersonOfferCaption
                                        .tr(),
                                    decreaseLabel: LocaleKeys
                                        .requestPersonDecreaseOffer
                                        .tr(),
                                    increaseLabel: LocaleKeys
                                        .requestPersonIncreaseOffer
                                        .tr(),
                                    onDecrease: state.price > 0
                                        ? () => _cubit.doIntent(
                                              intent: DecreasePriceIntent(),
                                            )
                                        : null,
                                    onIncrease: () => _cubit.doIntent(
                                      intent: IncreasePriceIntent(),
                                    ),
                                  ),
                                  if (keyboardOpen) sendButton,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!keyboardOpen)
                  TcStickyActions(child: TcContentWidth(child: sendButton)),
              ],
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

class AdmissionDetailScreen extends ConsumerWidget {
  final AdmissionModel admission;
  const AdmissionDetailScreen({Key? key, required this.admission}) : super(key: key);

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.sp(Spacing.xs)),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: context.sp(13.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.screenWidth),
            child: Text(
              value,
              softWrap: true,
              style: TextStyle(fontSize: context.sp(13.5)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          '${AppStrings.t(ref, 'admissionLabel')} ${admission.admissionId}',
          overflow: TextOverflow.ellipsis,
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: context.pagePadding,
          child: ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.t(ref, 'patientLabel')}: ${admission.patientName ?? admission.patientId}',
                  style: TextStyle(
                    fontSize: context.sp(18),
                    fontWeight: FontWeight.bold,
                  ),
                  softWrap: true,
                ),
                SizedBox(height: context.sp(Spacing.sm)),
                _row(context, AppStrings.t(ref, 'fieldWard'), admission.wardName ?? admission.wardId ?? '—'),
                _row(context, AppStrings.t(ref, 'fieldBed'), admission.bedNumber ?? admission.bedId ?? '—'),
                _row(context, AppStrings.t(ref, 'fieldType'), admission.admissionType),
                _row(context, AppStrings.t(ref, 'fieldStatus'), admission.status),
                _row(context, AppStrings.t(ref, 'fieldDiagnosis'), admission.admissionDiagnosis ?? '—'),
                _row(context, AppStrings.t(ref, 'fieldAdmitted'), '${admission.admissionDate.toLocal()}'),
                _row(
                  context,
                  AppStrings.t(ref, 'fieldExpectedDischarge'),
                  '${admission.expectedDischargeDate?.toLocal() ?? '—'}',
                ),
                _row(
                  context,
                  AppStrings.t(ref, 'fieldActualDischarge'),
                  '${admission.actualDischargeDate?.toLocal() ?? '—'}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

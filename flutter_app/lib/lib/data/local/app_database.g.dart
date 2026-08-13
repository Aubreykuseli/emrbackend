// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalPatientsTable extends LocalPatients
    with TableInfo<$LocalPatientsTable, LocalPatient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPatientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hospitalNoMeta = const VerificationMeta(
    'hospitalNo',
  );
  @override
  late final GeneratedColumn<String> hospitalNo = GeneratedColumn<String>(
    'hospital_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _middleNameMeta = const VerificationMeta(
    'middleName',
  );
  @override
  late final GeneratedColumn<String> middleName = GeneratedColumn<String>(
    'middle_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nationalIdEncryptedMeta =
      const VerificationMeta('nationalIdEncrypted');
  @override
  late final GeneratedColumn<String> nationalIdEncrypted =
      GeneratedColumn<String>(
        'national_id_encrypted',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneAltMeta = const VerificationMeta(
    'phoneAlt',
  );
  @override
  late final GeneratedColumn<String> phoneAlt = GeneratedColumn<String>(
    'phone_alt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _villageMeta = const VerificationMeta(
    'village',
  );
  @override
  late final GeneratedColumn<String> village = GeneratedColumn<String>(
    'village',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _districtMeta = const VerificationMeta(
    'district',
  );
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
    'district',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderIdentityMeta = const VerificationMeta(
    'genderIdentity',
  );
  @override
  late final GeneratedColumn<String> genderIdentity = GeneratedColumn<String>(
    'gender_identity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<String> dateOfBirth = GeneratedColumn<String>(
    'date_of_birth',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageYearsMeta = const VerificationMeta(
    'ageYears',
  );
  @override
  late final GeneratedColumn<int> ageYears = GeneratedColumn<int>(
    'age_years',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nokNameMeta = const VerificationMeta(
    'nokName',
  );
  @override
  late final GeneratedColumn<String> nokName = GeneratedColumn<String>(
    'nok_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nokPhoneMeta = const VerificationMeta(
    'nokPhone',
  );
  @override
  late final GeneratedColumn<String> nokPhone = GeneratedColumn<String>(
    'nok_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nokRelationshipMeta = const VerificationMeta(
    'nokRelationship',
  );
  @override
  late final GeneratedColumn<String> nokRelationship = GeneratedColumn<String>(
    'nok_relationship',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nokAddressMeta = const VerificationMeta(
    'nokAddress',
  );
  @override
  late final GeneratedColumn<String> nokAddress = GeneratedColumn<String>(
    'nok_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDeceasedMeta = const VerificationMeta(
    'isDeceased',
  );
  @override
  late final GeneratedColumn<bool> isDeceased = GeneratedColumn<bool>(
    'is_deceased',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deceased" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dateOfDeathMeta = const VerificationMeta(
    'dateOfDeath',
  );
  @override
  late final GeneratedColumn<String> dateOfDeath = GeneratedColumn<String>(
    'date_of_death',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    hospitalNo,
    firstName,
    middleName,
    lastName,
    nationalIdEncrypted,
    phone,
    phoneAlt,
    email,
    address,
    village,
    district,
    region,
    country,
    sex,
    genderIdentity,
    category,
    dateOfBirth,
    ageYears,
    imageUrl,
    nokName,
    nokPhone,
    nokRelationship,
    nokAddress,
    isDeceased,
    dateOfDeath,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_patients';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPatient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('hospital_no')) {
      context.handle(
        _hospitalNoMeta,
        hospitalNo.isAcceptableOrUnknown(data['hospital_no']!, _hospitalNoMeta),
      );
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('middle_name')) {
      context.handle(
        _middleNameMeta,
        middleName.isAcceptableOrUnknown(data['middle_name']!, _middleNameMeta),
      );
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNameMeta);
    }
    if (data.containsKey('national_id_encrypted')) {
      context.handle(
        _nationalIdEncryptedMeta,
        nationalIdEncrypted.isAcceptableOrUnknown(
          data['national_id_encrypted']!,
          _nationalIdEncryptedMeta,
        ),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('phone_alt')) {
      context.handle(
        _phoneAltMeta,
        phoneAlt.isAcceptableOrUnknown(data['phone_alt']!, _phoneAltMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('village')) {
      context.handle(
        _villageMeta,
        village.isAcceptableOrUnknown(data['village']!, _villageMeta),
      );
    }
    if (data.containsKey('district')) {
      context.handle(
        _districtMeta,
        district.isAcceptableOrUnknown(data['district']!, _districtMeta),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    }
    if (data.containsKey('gender_identity')) {
      context.handle(
        _genderIdentityMeta,
        genderIdentity.isAcceptableOrUnknown(
          data['gender_identity']!,
          _genderIdentityMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    }
    if (data.containsKey('age_years')) {
      context.handle(
        _ageYearsMeta,
        ageYears.isAcceptableOrUnknown(data['age_years']!, _ageYearsMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('nok_name')) {
      context.handle(
        _nokNameMeta,
        nokName.isAcceptableOrUnknown(data['nok_name']!, _nokNameMeta),
      );
    }
    if (data.containsKey('nok_phone')) {
      context.handle(
        _nokPhoneMeta,
        nokPhone.isAcceptableOrUnknown(data['nok_phone']!, _nokPhoneMeta),
      );
    }
    if (data.containsKey('nok_relationship')) {
      context.handle(
        _nokRelationshipMeta,
        nokRelationship.isAcceptableOrUnknown(
          data['nok_relationship']!,
          _nokRelationshipMeta,
        ),
      );
    }
    if (data.containsKey('nok_address')) {
      context.handle(
        _nokAddressMeta,
        nokAddress.isAcceptableOrUnknown(data['nok_address']!, _nokAddressMeta),
      );
    }
    if (data.containsKey('is_deceased')) {
      context.handle(
        _isDeceasedMeta,
        isDeceased.isAcceptableOrUnknown(data['is_deceased']!, _isDeceasedMeta),
      );
    }
    if (data.containsKey('date_of_death')) {
      context.handle(
        _dateOfDeathMeta,
        dateOfDeath.isAcceptableOrUnknown(
          data['date_of_death']!,
          _dateOfDeathMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPatient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPatient(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      hospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hospital_no'],
      ),
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      )!,
      middleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}middle_name'],
      ),
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      )!,
      nationalIdEncrypted: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}national_id_encrypted'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      phoneAlt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_alt'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      village: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}village'],
      ),
      district: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district'],
      ),
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      ),
      genderIdentity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender_identity'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_of_birth'],
      ),
      ageYears: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age_years'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      nokName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nok_name'],
      ),
      nokPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nok_phone'],
      ),
      nokRelationship: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nok_relationship'],
      ),
      nokAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nok_address'],
      ),
      isDeceased: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deceased'],
      )!,
      dateOfDeath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_of_death'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
    );
  }

  @override
  $LocalPatientsTable createAlias(String alias) {
    return $LocalPatientsTable(attachedDatabase, alias);
  }
}

class LocalPatient extends DataClass implements Insertable<LocalPatient> {
  final String id;
  final String? localOnlyId;
  final String? hospitalNo;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String? nationalIdEncrypted;
  final String? phone;
  final String? phoneAlt;
  final String? email;
  final String? address;
  final String? village;
  final String? district;
  final String? region;
  final String? country;
  final String? sex;
  final String? genderIdentity;
  final String? category;
  final String? dateOfBirth;
  final int? ageYears;
  final String? imageUrl;
  final String? nokName;
  final String? nokPhone;
  final String? nokRelationship;
  final String? nokAddress;
  final bool isDeceased;
  final String? dateOfDeath;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  const LocalPatient({
    required this.id,
    this.localOnlyId,
    this.hospitalNo,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.nationalIdEncrypted,
    this.phone,
    this.phoneAlt,
    this.email,
    this.address,
    this.village,
    this.district,
    this.region,
    this.country,
    this.sex,
    this.genderIdentity,
    this.category,
    this.dateOfBirth,
    this.ageYears,
    this.imageUrl,
    this.nokName,
    this.nokPhone,
    this.nokRelationship,
    this.nokAddress,
    required this.isDeceased,
    this.dateOfDeath,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    if (!nullToAbsent || hospitalNo != null) {
      map['hospital_no'] = Variable<String>(hospitalNo);
    }
    map['first_name'] = Variable<String>(firstName);
    if (!nullToAbsent || middleName != null) {
      map['middle_name'] = Variable<String>(middleName);
    }
    map['last_name'] = Variable<String>(lastName);
    if (!nullToAbsent || nationalIdEncrypted != null) {
      map['national_id_encrypted'] = Variable<String>(nationalIdEncrypted);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || phoneAlt != null) {
      map['phone_alt'] = Variable<String>(phoneAlt);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || village != null) {
      map['village'] = Variable<String>(village);
    }
    if (!nullToAbsent || district != null) {
      map['district'] = Variable<String>(district);
    }
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || sex != null) {
      map['sex'] = Variable<String>(sex);
    }
    if (!nullToAbsent || genderIdentity != null) {
      map['gender_identity'] = Variable<String>(genderIdentity);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || dateOfBirth != null) {
      map['date_of_birth'] = Variable<String>(dateOfBirth);
    }
    if (!nullToAbsent || ageYears != null) {
      map['age_years'] = Variable<int>(ageYears);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || nokName != null) {
      map['nok_name'] = Variable<String>(nokName);
    }
    if (!nullToAbsent || nokPhone != null) {
      map['nok_phone'] = Variable<String>(nokPhone);
    }
    if (!nullToAbsent || nokRelationship != null) {
      map['nok_relationship'] = Variable<String>(nokRelationship);
    }
    if (!nullToAbsent || nokAddress != null) {
      map['nok_address'] = Variable<String>(nokAddress);
    }
    map['is_deceased'] = Variable<bool>(isDeceased);
    if (!nullToAbsent || dateOfDeath != null) {
      map['date_of_death'] = Variable<String>(dateOfDeath);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    return map;
  }

  LocalPatientsCompanion toCompanion(bool nullToAbsent) {
    return LocalPatientsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      hospitalNo: hospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(hospitalNo),
      firstName: Value(firstName),
      middleName: middleName == null && nullToAbsent
          ? const Value.absent()
          : Value(middleName),
      lastName: Value(lastName),
      nationalIdEncrypted: nationalIdEncrypted == null && nullToAbsent
          ? const Value.absent()
          : Value(nationalIdEncrypted),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      phoneAlt: phoneAlt == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneAlt),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      village: village == null && nullToAbsent
          ? const Value.absent()
          : Value(village),
      district: district == null && nullToAbsent
          ? const Value.absent()
          : Value(district),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      sex: sex == null && nullToAbsent ? const Value.absent() : Value(sex),
      genderIdentity: genderIdentity == null && nullToAbsent
          ? const Value.absent()
          : Value(genderIdentity),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      dateOfBirth: dateOfBirth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfBirth),
      ageYears: ageYears == null && nullToAbsent
          ? const Value.absent()
          : Value(ageYears),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      nokName: nokName == null && nullToAbsent
          ? const Value.absent()
          : Value(nokName),
      nokPhone: nokPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(nokPhone),
      nokRelationship: nokRelationship == null && nullToAbsent
          ? const Value.absent()
          : Value(nokRelationship),
      nokAddress: nokAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(nokAddress),
      isDeceased: Value(isDeceased),
      dateOfDeath: dateOfDeath == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfDeath),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
    );
  }

  factory LocalPatient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPatient(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      hospitalNo: serializer.fromJson<String?>(json['hospitalNo']),
      firstName: serializer.fromJson<String>(json['firstName']),
      middleName: serializer.fromJson<String?>(json['middleName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      nationalIdEncrypted: serializer.fromJson<String?>(
        json['nationalIdEncrypted'],
      ),
      phone: serializer.fromJson<String?>(json['phone']),
      phoneAlt: serializer.fromJson<String?>(json['phoneAlt']),
      email: serializer.fromJson<String?>(json['email']),
      address: serializer.fromJson<String?>(json['address']),
      village: serializer.fromJson<String?>(json['village']),
      district: serializer.fromJson<String?>(json['district']),
      region: serializer.fromJson<String?>(json['region']),
      country: serializer.fromJson<String?>(json['country']),
      sex: serializer.fromJson<String?>(json['sex']),
      genderIdentity: serializer.fromJson<String?>(json['genderIdentity']),
      category: serializer.fromJson<String?>(json['category']),
      dateOfBirth: serializer.fromJson<String?>(json['dateOfBirth']),
      ageYears: serializer.fromJson<int?>(json['ageYears']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      nokName: serializer.fromJson<String?>(json['nokName']),
      nokPhone: serializer.fromJson<String?>(json['nokPhone']),
      nokRelationship: serializer.fromJson<String?>(json['nokRelationship']),
      nokAddress: serializer.fromJson<String?>(json['nokAddress']),
      isDeceased: serializer.fromJson<bool>(json['isDeceased']),
      dateOfDeath: serializer.fromJson<String?>(json['dateOfDeath']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'hospitalNo': serializer.toJson<String?>(hospitalNo),
      'firstName': serializer.toJson<String>(firstName),
      'middleName': serializer.toJson<String?>(middleName),
      'lastName': serializer.toJson<String>(lastName),
      'nationalIdEncrypted': serializer.toJson<String?>(nationalIdEncrypted),
      'phone': serializer.toJson<String?>(phone),
      'phoneAlt': serializer.toJson<String?>(phoneAlt),
      'email': serializer.toJson<String?>(email),
      'address': serializer.toJson<String?>(address),
      'village': serializer.toJson<String?>(village),
      'district': serializer.toJson<String?>(district),
      'region': serializer.toJson<String?>(region),
      'country': serializer.toJson<String?>(country),
      'sex': serializer.toJson<String?>(sex),
      'genderIdentity': serializer.toJson<String?>(genderIdentity),
      'category': serializer.toJson<String?>(category),
      'dateOfBirth': serializer.toJson<String?>(dateOfBirth),
      'ageYears': serializer.toJson<int?>(ageYears),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'nokName': serializer.toJson<String?>(nokName),
      'nokPhone': serializer.toJson<String?>(nokPhone),
      'nokRelationship': serializer.toJson<String?>(nokRelationship),
      'nokAddress': serializer.toJson<String?>(nokAddress),
      'isDeceased': serializer.toJson<bool>(isDeceased),
      'dateOfDeath': serializer.toJson<String?>(dateOfDeath),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
    };
  }

  LocalPatient copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    Value<String?> hospitalNo = const Value.absent(),
    String? firstName,
    Value<String?> middleName = const Value.absent(),
    String? lastName,
    Value<String?> nationalIdEncrypted = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> phoneAlt = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> village = const Value.absent(),
    Value<String?> district = const Value.absent(),
    Value<String?> region = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> sex = const Value.absent(),
    Value<String?> genderIdentity = const Value.absent(),
    Value<String?> category = const Value.absent(),
    Value<String?> dateOfBirth = const Value.absent(),
    Value<int?> ageYears = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> nokName = const Value.absent(),
    Value<String?> nokPhone = const Value.absent(),
    Value<String?> nokRelationship = const Value.absent(),
    Value<String?> nokAddress = const Value.absent(),
    bool? isDeceased,
    Value<String?> dateOfDeath = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
  }) => LocalPatient(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    hospitalNo: hospitalNo.present ? hospitalNo.value : this.hospitalNo,
    firstName: firstName ?? this.firstName,
    middleName: middleName.present ? middleName.value : this.middleName,
    lastName: lastName ?? this.lastName,
    nationalIdEncrypted: nationalIdEncrypted.present
        ? nationalIdEncrypted.value
        : this.nationalIdEncrypted,
    phone: phone.present ? phone.value : this.phone,
    phoneAlt: phoneAlt.present ? phoneAlt.value : this.phoneAlt,
    email: email.present ? email.value : this.email,
    address: address.present ? address.value : this.address,
    village: village.present ? village.value : this.village,
    district: district.present ? district.value : this.district,
    region: region.present ? region.value : this.region,
    country: country.present ? country.value : this.country,
    sex: sex.present ? sex.value : this.sex,
    genderIdentity: genderIdentity.present
        ? genderIdentity.value
        : this.genderIdentity,
    category: category.present ? category.value : this.category,
    dateOfBirth: dateOfBirth.present ? dateOfBirth.value : this.dateOfBirth,
    ageYears: ageYears.present ? ageYears.value : this.ageYears,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    nokName: nokName.present ? nokName.value : this.nokName,
    nokPhone: nokPhone.present ? nokPhone.value : this.nokPhone,
    nokRelationship: nokRelationship.present
        ? nokRelationship.value
        : this.nokRelationship,
    nokAddress: nokAddress.present ? nokAddress.value : this.nokAddress,
    isDeceased: isDeceased ?? this.isDeceased,
    dateOfDeath: dateOfDeath.present ? dateOfDeath.value : this.dateOfDeath,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
  );
  LocalPatient copyWithCompanion(LocalPatientsCompanion data) {
    return LocalPatient(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      hospitalNo: data.hospitalNo.present
          ? data.hospitalNo.value
          : this.hospitalNo,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      middleName: data.middleName.present
          ? data.middleName.value
          : this.middleName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      nationalIdEncrypted: data.nationalIdEncrypted.present
          ? data.nationalIdEncrypted.value
          : this.nationalIdEncrypted,
      phone: data.phone.present ? data.phone.value : this.phone,
      phoneAlt: data.phoneAlt.present ? data.phoneAlt.value : this.phoneAlt,
      email: data.email.present ? data.email.value : this.email,
      address: data.address.present ? data.address.value : this.address,
      village: data.village.present ? data.village.value : this.village,
      district: data.district.present ? data.district.value : this.district,
      region: data.region.present ? data.region.value : this.region,
      country: data.country.present ? data.country.value : this.country,
      sex: data.sex.present ? data.sex.value : this.sex,
      genderIdentity: data.genderIdentity.present
          ? data.genderIdentity.value
          : this.genderIdentity,
      category: data.category.present ? data.category.value : this.category,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      ageYears: data.ageYears.present ? data.ageYears.value : this.ageYears,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      nokName: data.nokName.present ? data.nokName.value : this.nokName,
      nokPhone: data.nokPhone.present ? data.nokPhone.value : this.nokPhone,
      nokRelationship: data.nokRelationship.present
          ? data.nokRelationship.value
          : this.nokRelationship,
      nokAddress: data.nokAddress.present
          ? data.nokAddress.value
          : this.nokAddress,
      isDeceased: data.isDeceased.present
          ? data.isDeceased.value
          : this.isDeceased,
      dateOfDeath: data.dateOfDeath.present
          ? data.dateOfDeath.value
          : this.dateOfDeath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPatient(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('hospitalNo: $hospitalNo, ')
          ..write('firstName: $firstName, ')
          ..write('middleName: $middleName, ')
          ..write('lastName: $lastName, ')
          ..write('nationalIdEncrypted: $nationalIdEncrypted, ')
          ..write('phone: $phone, ')
          ..write('phoneAlt: $phoneAlt, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('village: $village, ')
          ..write('district: $district, ')
          ..write('region: $region, ')
          ..write('country: $country, ')
          ..write('sex: $sex, ')
          ..write('genderIdentity: $genderIdentity, ')
          ..write('category: $category, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('ageYears: $ageYears, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('nokName: $nokName, ')
          ..write('nokPhone: $nokPhone, ')
          ..write('nokRelationship: $nokRelationship, ')
          ..write('nokAddress: $nokAddress, ')
          ..write('isDeceased: $isDeceased, ')
          ..write('dateOfDeath: $dateOfDeath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    hospitalNo,
    firstName,
    middleName,
    lastName,
    nationalIdEncrypted,
    phone,
    phoneAlt,
    email,
    address,
    village,
    district,
    region,
    country,
    sex,
    genderIdentity,
    category,
    dateOfBirth,
    ageYears,
    imageUrl,
    nokName,
    nokPhone,
    nokRelationship,
    nokAddress,
    isDeceased,
    dateOfDeath,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPatient &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.hospitalNo == this.hospitalNo &&
          other.firstName == this.firstName &&
          other.middleName == this.middleName &&
          other.lastName == this.lastName &&
          other.nationalIdEncrypted == this.nationalIdEncrypted &&
          other.phone == this.phone &&
          other.phoneAlt == this.phoneAlt &&
          other.email == this.email &&
          other.address == this.address &&
          other.village == this.village &&
          other.district == this.district &&
          other.region == this.region &&
          other.country == this.country &&
          other.sex == this.sex &&
          other.genderIdentity == this.genderIdentity &&
          other.category == this.category &&
          other.dateOfBirth == this.dateOfBirth &&
          other.ageYears == this.ageYears &&
          other.imageUrl == this.imageUrl &&
          other.nokName == this.nokName &&
          other.nokPhone == this.nokPhone &&
          other.nokRelationship == this.nokRelationship &&
          other.nokAddress == this.nokAddress &&
          other.isDeceased == this.isDeceased &&
          other.dateOfDeath == this.dateOfDeath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges);
}

class LocalPatientsCompanion extends UpdateCompanion<LocalPatient> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String?> hospitalNo;
  final Value<String> firstName;
  final Value<String?> middleName;
  final Value<String> lastName;
  final Value<String?> nationalIdEncrypted;
  final Value<String?> phone;
  final Value<String?> phoneAlt;
  final Value<String?> email;
  final Value<String?> address;
  final Value<String?> village;
  final Value<String?> district;
  final Value<String?> region;
  final Value<String?> country;
  final Value<String?> sex;
  final Value<String?> genderIdentity;
  final Value<String?> category;
  final Value<String?> dateOfBirth;
  final Value<int?> ageYears;
  final Value<String?> imageUrl;
  final Value<String?> nokName;
  final Value<String?> nokPhone;
  final Value<String?> nokRelationship;
  final Value<String?> nokAddress;
  final Value<bool> isDeceased;
  final Value<String?> dateOfDeath;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<int> rowid;
  const LocalPatientsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.hospitalNo = const Value.absent(),
    this.firstName = const Value.absent(),
    this.middleName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.nationalIdEncrypted = const Value.absent(),
    this.phone = const Value.absent(),
    this.phoneAlt = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.village = const Value.absent(),
    this.district = const Value.absent(),
    this.region = const Value.absent(),
    this.country = const Value.absent(),
    this.sex = const Value.absent(),
    this.genderIdentity = const Value.absent(),
    this.category = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.ageYears = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.nokName = const Value.absent(),
    this.nokPhone = const Value.absent(),
    this.nokRelationship = const Value.absent(),
    this.nokAddress = const Value.absent(),
    this.isDeceased = const Value.absent(),
    this.dateOfDeath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPatientsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    this.hospitalNo = const Value.absent(),
    required String firstName,
    this.middleName = const Value.absent(),
    required String lastName,
    this.nationalIdEncrypted = const Value.absent(),
    this.phone = const Value.absent(),
    this.phoneAlt = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.village = const Value.absent(),
    this.district = const Value.absent(),
    this.region = const Value.absent(),
    this.country = const Value.absent(),
    this.sex = const Value.absent(),
    this.genderIdentity = const Value.absent(),
    this.category = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.ageYears = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.nokName = const Value.absent(),
    this.nokPhone = const Value.absent(),
    this.nokRelationship = const Value.absent(),
    this.nokAddress = const Value.absent(),
    this.isDeceased = const Value.absent(),
    this.dateOfDeath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       firstName = Value(firstName),
       lastName = Value(lastName);
  static Insertable<LocalPatient> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? hospitalNo,
    Expression<String>? firstName,
    Expression<String>? middleName,
    Expression<String>? lastName,
    Expression<String>? nationalIdEncrypted,
    Expression<String>? phone,
    Expression<String>? phoneAlt,
    Expression<String>? email,
    Expression<String>? address,
    Expression<String>? village,
    Expression<String>? district,
    Expression<String>? region,
    Expression<String>? country,
    Expression<String>? sex,
    Expression<String>? genderIdentity,
    Expression<String>? category,
    Expression<String>? dateOfBirth,
    Expression<int>? ageYears,
    Expression<String>? imageUrl,
    Expression<String>? nokName,
    Expression<String>? nokPhone,
    Expression<String>? nokRelationship,
    Expression<String>? nokAddress,
    Expression<bool>? isDeceased,
    Expression<String>? dateOfDeath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (hospitalNo != null) 'hospital_no': hospitalNo,
      if (firstName != null) 'first_name': firstName,
      if (middleName != null) 'middle_name': middleName,
      if (lastName != null) 'last_name': lastName,
      if (nationalIdEncrypted != null)
        'national_id_encrypted': nationalIdEncrypted,
      if (phone != null) 'phone': phone,
      if (phoneAlt != null) 'phone_alt': phoneAlt,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (village != null) 'village': village,
      if (district != null) 'district': district,
      if (region != null) 'region': region,
      if (country != null) 'country': country,
      if (sex != null) 'sex': sex,
      if (genderIdentity != null) 'gender_identity': genderIdentity,
      if (category != null) 'category': category,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (ageYears != null) 'age_years': ageYears,
      if (imageUrl != null) 'image_url': imageUrl,
      if (nokName != null) 'nok_name': nokName,
      if (nokPhone != null) 'nok_phone': nokPhone,
      if (nokRelationship != null) 'nok_relationship': nokRelationship,
      if (nokAddress != null) 'nok_address': nokAddress,
      if (isDeceased != null) 'is_deceased': isDeceased,
      if (dateOfDeath != null) 'date_of_death': dateOfDeath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPatientsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String?>? hospitalNo,
    Value<String>? firstName,
    Value<String?>? middleName,
    Value<String>? lastName,
    Value<String?>? nationalIdEncrypted,
    Value<String?>? phone,
    Value<String?>? phoneAlt,
    Value<String?>? email,
    Value<String?>? address,
    Value<String?>? village,
    Value<String?>? district,
    Value<String?>? region,
    Value<String?>? country,
    Value<String?>? sex,
    Value<String?>? genderIdentity,
    Value<String?>? category,
    Value<String?>? dateOfBirth,
    Value<int?>? ageYears,
    Value<String?>? imageUrl,
    Value<String?>? nokName,
    Value<String?>? nokPhone,
    Value<String?>? nokRelationship,
    Value<String?>? nokAddress,
    Value<bool>? isDeceased,
    Value<String?>? dateOfDeath,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<int>? rowid,
  }) {
    return LocalPatientsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      hospitalNo: hospitalNo ?? this.hospitalNo,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      nationalIdEncrypted: nationalIdEncrypted ?? this.nationalIdEncrypted,
      phone: phone ?? this.phone,
      phoneAlt: phoneAlt ?? this.phoneAlt,
      email: email ?? this.email,
      address: address ?? this.address,
      village: village ?? this.village,
      district: district ?? this.district,
      region: region ?? this.region,
      country: country ?? this.country,
      sex: sex ?? this.sex,
      genderIdentity: genderIdentity ?? this.genderIdentity,
      category: category ?? this.category,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      ageYears: ageYears ?? this.ageYears,
      imageUrl: imageUrl ?? this.imageUrl,
      nokName: nokName ?? this.nokName,
      nokPhone: nokPhone ?? this.nokPhone,
      nokRelationship: nokRelationship ?? this.nokRelationship,
      nokAddress: nokAddress ?? this.nokAddress,
      isDeceased: isDeceased ?? this.isDeceased,
      dateOfDeath: dateOfDeath ?? this.dateOfDeath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (hospitalNo.present) {
      map['hospital_no'] = Variable<String>(hospitalNo.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (middleName.present) {
      map['middle_name'] = Variable<String>(middleName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (nationalIdEncrypted.present) {
      map['national_id_encrypted'] = Variable<String>(
        nationalIdEncrypted.value,
      );
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (phoneAlt.present) {
      map['phone_alt'] = Variable<String>(phoneAlt.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (village.present) {
      map['village'] = Variable<String>(village.value);
    }
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (genderIdentity.present) {
      map['gender_identity'] = Variable<String>(genderIdentity.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<String>(dateOfBirth.value);
    }
    if (ageYears.present) {
      map['age_years'] = Variable<int>(ageYears.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (nokName.present) {
      map['nok_name'] = Variable<String>(nokName.value);
    }
    if (nokPhone.present) {
      map['nok_phone'] = Variable<String>(nokPhone.value);
    }
    if (nokRelationship.present) {
      map['nok_relationship'] = Variable<String>(nokRelationship.value);
    }
    if (nokAddress.present) {
      map['nok_address'] = Variable<String>(nokAddress.value);
    }
    if (isDeceased.present) {
      map['is_deceased'] = Variable<bool>(isDeceased.value);
    }
    if (dateOfDeath.present) {
      map['date_of_death'] = Variable<String>(dateOfDeath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPatientsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('hospitalNo: $hospitalNo, ')
          ..write('firstName: $firstName, ')
          ..write('middleName: $middleName, ')
          ..write('lastName: $lastName, ')
          ..write('nationalIdEncrypted: $nationalIdEncrypted, ')
          ..write('phone: $phone, ')
          ..write('phoneAlt: $phoneAlt, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('village: $village, ')
          ..write('district: $district, ')
          ..write('region: $region, ')
          ..write('country: $country, ')
          ..write('sex: $sex, ')
          ..write('genderIdentity: $genderIdentity, ')
          ..write('category: $category, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('ageYears: $ageYears, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('nokName: $nokName, ')
          ..write('nokPhone: $nokPhone, ')
          ..write('nokRelationship: $nokRelationship, ')
          ..write('nokAddress: $nokAddress, ')
          ..write('isDeceased: $isDeceased, ')
          ..write('dateOfDeath: $dateOfDeath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingMutationsTable extends PendingMutations
    with TableInfo<$PendingMutationsTable, PendingMutation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingMutationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictServerStateJsonMeta =
      const VerificationMeta('conflictServerStateJson');
  @override
  late final GeneratedColumn<String> conflictServerStateJson =
      GeneratedColumn<String>(
        'conflict_server_state_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    operation,
    payloadJson,
    baseVersion,
    createdAt,
    createdBy,
    status,
    retryCount,
    lastError,
    conflictServerStateJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_mutations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingMutation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('conflict_server_state_json')) {
      context.handle(
        _conflictServerStateJsonMeta,
        conflictServerStateJson.isAcceptableOrUnknown(
          data['conflict_server_state_json']!,
          _conflictServerStateJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingMutation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingMutation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      conflictServerStateJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_server_state_json'],
      ),
    );
  }

  @override
  $PendingMutationsTable createAlias(String alias) {
    return $PendingMutationsTable(attachedDatabase, alias);
  }
}

class PendingMutation extends DataClass implements Insertable<PendingMutation> {
  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final String payloadJson;
  final int? baseVersion;
  final DateTime createdAt;
  final String? createdBy;
  final String status;
  final int retryCount;
  final String? lastError;
  final String? conflictServerStateJson;
  const PendingMutation({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    this.baseVersion,
    required this.createdAt,
    this.createdBy,
    required this.status,
    required this.retryCount,
    this.lastError,
    this.conflictServerStateJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<int>(baseVersion);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || conflictServerStateJson != null) {
      map['conflict_server_state_json'] = Variable<String>(
        conflictServerStateJson,
      );
    }
    return map;
  }

  PendingMutationsCompanion toCompanion(bool nullToAbsent) {
    return PendingMutationsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      createdAt: Value(createdAt),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      status: Value(status),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      conflictServerStateJson: conflictServerStateJson == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictServerStateJson),
    );
  }

  factory PendingMutation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingMutation(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      baseVersion: serializer.fromJson<int?>(json['baseVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      conflictServerStateJson: serializer.fromJson<String?>(
        json['conflictServerStateJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'baseVersion': serializer.toJson<int?>(baseVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String?>(createdBy),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'conflictServerStateJson': serializer.toJson<String?>(
        conflictServerStateJson,
      ),
    };
  }

  PendingMutation copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? operation,
    String? payloadJson,
    Value<int?> baseVersion = const Value.absent(),
    DateTime? createdAt,
    Value<String?> createdBy = const Value.absent(),
    String? status,
    int? retryCount,
    Value<String?> lastError = const Value.absent(),
    Value<String?> conflictServerStateJson = const Value.absent(),
  }) => PendingMutation(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    payloadJson: payloadJson ?? this.payloadJson,
    baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    status: status ?? this.status,
    retryCount: retryCount ?? this.retryCount,
    lastError: lastError.present ? lastError.value : this.lastError,
    conflictServerStateJson: conflictServerStateJson.present
        ? conflictServerStateJson.value
        : this.conflictServerStateJson,
  );
  PendingMutation copyWithCompanion(PendingMutationsCompanion data) {
    return PendingMutation(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      status: data.status.present ? data.status.value : this.status,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      conflictServerStateJson: data.conflictServerStateJson.present
          ? data.conflictServerStateJson.value
          : this.conflictServerStateJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingMutation(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('conflictServerStateJson: $conflictServerStateJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    operation,
    payloadJson,
    baseVersion,
    createdAt,
    createdBy,
    status,
    retryCount,
    lastError,
    conflictServerStateJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingMutation &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.baseVersion == this.baseVersion &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.conflictServerStateJson == this.conflictServerStateJson);
}

class PendingMutationsCompanion extends UpdateCompanion<PendingMutation> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<int?> baseVersion;
  final Value<DateTime> createdAt;
  final Value<String?> createdBy;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<String?> conflictServerStateJson;
  final Value<int> rowid;
  const PendingMutationsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.conflictServerStateJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingMutationsCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
    this.baseVersion = const Value.absent(),
    required DateTime createdAt,
    this.createdBy = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.conflictServerStateJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operation = Value(operation),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<PendingMutation> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<int>? baseVersion,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<String>? conflictServerStateJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (baseVersion != null) 'base_version': baseVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (conflictServerStateJson != null)
        'conflict_server_state_json': conflictServerStateJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingMutationsCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operation,
    Value<String>? payloadJson,
    Value<int?>? baseVersion,
    Value<DateTime>? createdAt,
    Value<String?>? createdBy,
    Value<String>? status,
    Value<int>? retryCount,
    Value<String?>? lastError,
    Value<String?>? conflictServerStateJson,
    Value<int>? rowid,
  }) {
    return PendingMutationsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      baseVersion: baseVersion ?? this.baseVersion,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      conflictServerStateJson:
          conflictServerStateJson ?? this.conflictServerStateJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (conflictServerStateJson.present) {
      map['conflict_server_state_json'] = Variable<String>(
        conflictServerStateJson.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingMutationsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('conflictServerStateJson: $conflictServerStateJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalQueueEntriesTable extends LocalQueueEntries
    with TableInfo<$LocalQueueEntriesTable, LocalQueueEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalQueueEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appointmentIdMeta = const VerificationMeta(
    'appointmentId',
  );
  @override
  late final GeneratedColumn<String> appointmentId = GeneratedColumn<String>(
    'appointment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _departmentIdMeta = const VerificationMeta(
    'departmentId',
  );
  @override
  late final GeneratedColumn<String> departmentId = GeneratedColumn<String>(
    'department_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('waiting'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkInTimeMeta = const VerificationMeta(
    'checkInTime',
  );
  @override
  late final GeneratedColumn<DateTime> checkInTime = GeneratedColumn<DateTime>(
    'check_in_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calledAtMeta = const VerificationMeta(
    'calledAt',
  );
  @override
  late final GeneratedColumn<DateTime> calledAt = GeneratedColumn<DateTime>(
    'called_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consultationStartMeta = const VerificationMeta(
    'consultationStart',
  );
  @override
  late final GeneratedColumn<DateTime> consultationStart =
      GeneratedColumn<DateTime>(
        'consultation_start',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _consultationEndMeta = const VerificationMeta(
    'consultationEnd',
  );
  @override
  late final GeneratedColumn<DateTime> consultationEnd =
      GeneratedColumn<DateTime>(
        'consultation_end',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _queuePositionMeta = const VerificationMeta(
    'queuePosition',
  );
  @override
  late final GeneratedColumn<int> queuePosition = GeneratedColumn<int>(
    'queue_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _appointmentReasonMeta = const VerificationMeta(
    'appointmentReason',
  );
  @override
  late final GeneratedColumn<String> appointmentReason =
      GeneratedColumn<String>(
        'appointment_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _appointmentTypeMeta = const VerificationMeta(
    'appointmentType',
  );
  @override
  late final GeneratedColumn<String> appointmentType = GeneratedColumn<String>(
    'appointment_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    appointmentId,
    patientId,
    departmentId,
    status,
    notes,
    checkInTime,
    calledAt,
    consultationStart,
    consultationEnd,
    queuePosition,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    appointmentReason,
    appointmentType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_queue_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalQueueEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('appointment_id')) {
      context.handle(
        _appointmentIdMeta,
        appointmentId.isAcceptableOrUnknown(
          data['appointment_id']!,
          _appointmentIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    }
    if (data.containsKey('department_id')) {
      context.handle(
        _departmentIdMeta,
        departmentId.isAcceptableOrUnknown(
          data['department_id']!,
          _departmentIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('check_in_time')) {
      context.handle(
        _checkInTimeMeta,
        checkInTime.isAcceptableOrUnknown(
          data['check_in_time']!,
          _checkInTimeMeta,
        ),
      );
    }
    if (data.containsKey('called_at')) {
      context.handle(
        _calledAtMeta,
        calledAt.isAcceptableOrUnknown(data['called_at']!, _calledAtMeta),
      );
    }
    if (data.containsKey('consultation_start')) {
      context.handle(
        _consultationStartMeta,
        consultationStart.isAcceptableOrUnknown(
          data['consultation_start']!,
          _consultationStartMeta,
        ),
      );
    }
    if (data.containsKey('consultation_end')) {
      context.handle(
        _consultationEndMeta,
        consultationEnd.isAcceptableOrUnknown(
          data['consultation_end']!,
          _consultationEndMeta,
        ),
      );
    }
    if (data.containsKey('queue_position')) {
      context.handle(
        _queuePositionMeta,
        queuePosition.isAcceptableOrUnknown(
          data['queue_position']!,
          _queuePositionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('appointment_reason')) {
      context.handle(
        _appointmentReasonMeta,
        appointmentReason.isAcceptableOrUnknown(
          data['appointment_reason']!,
          _appointmentReasonMeta,
        ),
      );
    }
    if (data.containsKey('appointment_type')) {
      context.handle(
        _appointmentTypeMeta,
        appointmentType.isAcceptableOrUnknown(
          data['appointment_type']!,
          _appointmentTypeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalQueueEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalQueueEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      appointmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appointment_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      ),
      departmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      checkInTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_time'],
      ),
      calledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}called_at'],
      ),
      consultationStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consultation_start'],
      ),
      consultationEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consultation_end'],
      ),
      queuePosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queue_position'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      appointmentReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appointment_reason'],
      ),
      appointmentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appointment_type'],
      ),
    );
  }

  @override
  $LocalQueueEntriesTable createAlias(String alias) {
    return $LocalQueueEntriesTable(attachedDatabase, alias);
  }
}

class LocalQueueEntry extends DataClass implements Insertable<LocalQueueEntry> {
  final String id;
  final String? localOnlyId;
  final String? appointmentId;
  final String? patientId;
  final String? departmentId;
  final String status;
  final String? notes;
  final DateTime? checkInTime;
  final DateTime? calledAt;
  final DateTime? consultationStart;
  final DateTime? consultationEnd;
  final int queuePosition;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? appointmentReason;
  final String? appointmentType;
  const LocalQueueEntry({
    required this.id,
    this.localOnlyId,
    this.appointmentId,
    this.patientId,
    this.departmentId,
    required this.status,
    this.notes,
    this.checkInTime,
    this.calledAt,
    this.consultationStart,
    this.consultationEnd,
    required this.queuePosition,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.appointmentReason,
    this.appointmentType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    if (!nullToAbsent || appointmentId != null) {
      map['appointment_id'] = Variable<String>(appointmentId);
    }
    if (!nullToAbsent || patientId != null) {
      map['patient_id'] = Variable<String>(patientId);
    }
    if (!nullToAbsent || departmentId != null) {
      map['department_id'] = Variable<String>(departmentId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || checkInTime != null) {
      map['check_in_time'] = Variable<DateTime>(checkInTime);
    }
    if (!nullToAbsent || calledAt != null) {
      map['called_at'] = Variable<DateTime>(calledAt);
    }
    if (!nullToAbsent || consultationStart != null) {
      map['consultation_start'] = Variable<DateTime>(consultationStart);
    }
    if (!nullToAbsent || consultationEnd != null) {
      map['consultation_end'] = Variable<DateTime>(consultationEnd);
    }
    map['queue_position'] = Variable<int>(queuePosition);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || appointmentReason != null) {
      map['appointment_reason'] = Variable<String>(appointmentReason);
    }
    if (!nullToAbsent || appointmentType != null) {
      map['appointment_type'] = Variable<String>(appointmentType);
    }
    return map;
  }

  LocalQueueEntriesCompanion toCompanion(bool nullToAbsent) {
    return LocalQueueEntriesCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      appointmentId: appointmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(appointmentId),
      patientId: patientId == null && nullToAbsent
          ? const Value.absent()
          : Value(patientId),
      departmentId: departmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(departmentId),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      checkInTime: checkInTime == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInTime),
      calledAt: calledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(calledAt),
      consultationStart: consultationStart == null && nullToAbsent
          ? const Value.absent()
          : Value(consultationStart),
      consultationEnd: consultationEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(consultationEnd),
      queuePosition: Value(queuePosition),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      appointmentReason: appointmentReason == null && nullToAbsent
          ? const Value.absent()
          : Value(appointmentReason),
      appointmentType: appointmentType == null && nullToAbsent
          ? const Value.absent()
          : Value(appointmentType),
    );
  }

  factory LocalQueueEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalQueueEntry(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      appointmentId: serializer.fromJson<String?>(json['appointmentId']),
      patientId: serializer.fromJson<String?>(json['patientId']),
      departmentId: serializer.fromJson<String?>(json['departmentId']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      checkInTime: serializer.fromJson<DateTime?>(json['checkInTime']),
      calledAt: serializer.fromJson<DateTime?>(json['calledAt']),
      consultationStart: serializer.fromJson<DateTime?>(
        json['consultationStart'],
      ),
      consultationEnd: serializer.fromJson<DateTime?>(json['consultationEnd']),
      queuePosition: serializer.fromJson<int>(json['queuePosition']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      appointmentReason: serializer.fromJson<String?>(
        json['appointmentReason'],
      ),
      appointmentType: serializer.fromJson<String?>(json['appointmentType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'appointmentId': serializer.toJson<String?>(appointmentId),
      'patientId': serializer.toJson<String?>(patientId),
      'departmentId': serializer.toJson<String?>(departmentId),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'checkInTime': serializer.toJson<DateTime?>(checkInTime),
      'calledAt': serializer.toJson<DateTime?>(calledAt),
      'consultationStart': serializer.toJson<DateTime?>(consultationStart),
      'consultationEnd': serializer.toJson<DateTime?>(consultationEnd),
      'queuePosition': serializer.toJson<int>(queuePosition),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'appointmentReason': serializer.toJson<String?>(appointmentReason),
      'appointmentType': serializer.toJson<String?>(appointmentType),
    };
  }

  LocalQueueEntry copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    Value<String?> appointmentId = const Value.absent(),
    Value<String?> patientId = const Value.absent(),
    Value<String?> departmentId = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> checkInTime = const Value.absent(),
    Value<DateTime?> calledAt = const Value.absent(),
    Value<DateTime?> consultationStart = const Value.absent(),
    Value<DateTime?> consultationEnd = const Value.absent(),
    int? queuePosition,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> appointmentReason = const Value.absent(),
    Value<String?> appointmentType = const Value.absent(),
  }) => LocalQueueEntry(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    appointmentId: appointmentId.present
        ? appointmentId.value
        : this.appointmentId,
    patientId: patientId.present ? patientId.value : this.patientId,
    departmentId: departmentId.present ? departmentId.value : this.departmentId,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    checkInTime: checkInTime.present ? checkInTime.value : this.checkInTime,
    calledAt: calledAt.present ? calledAt.value : this.calledAt,
    consultationStart: consultationStart.present
        ? consultationStart.value
        : this.consultationStart,
    consultationEnd: consultationEnd.present
        ? consultationEnd.value
        : this.consultationEnd,
    queuePosition: queuePosition ?? this.queuePosition,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    appointmentReason: appointmentReason.present
        ? appointmentReason.value
        : this.appointmentReason,
    appointmentType: appointmentType.present
        ? appointmentType.value
        : this.appointmentType,
  );
  LocalQueueEntry copyWithCompanion(LocalQueueEntriesCompanion data) {
    return LocalQueueEntry(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      appointmentId: data.appointmentId.present
          ? data.appointmentId.value
          : this.appointmentId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      departmentId: data.departmentId.present
          ? data.departmentId.value
          : this.departmentId,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      checkInTime: data.checkInTime.present
          ? data.checkInTime.value
          : this.checkInTime,
      calledAt: data.calledAt.present ? data.calledAt.value : this.calledAt,
      consultationStart: data.consultationStart.present
          ? data.consultationStart.value
          : this.consultationStart,
      consultationEnd: data.consultationEnd.present
          ? data.consultationEnd.value
          : this.consultationEnd,
      queuePosition: data.queuePosition.present
          ? data.queuePosition.value
          : this.queuePosition,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      appointmentReason: data.appointmentReason.present
          ? data.appointmentReason.value
          : this.appointmentReason,
      appointmentType: data.appointmentType.present
          ? data.appointmentType.value
          : this.appointmentType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalQueueEntry(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('appointmentId: $appointmentId, ')
          ..write('patientId: $patientId, ')
          ..write('departmentId: $departmentId, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('checkInTime: $checkInTime, ')
          ..write('calledAt: $calledAt, ')
          ..write('consultationStart: $consultationStart, ')
          ..write('consultationEnd: $consultationEnd, ')
          ..write('queuePosition: $queuePosition, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('appointmentReason: $appointmentReason, ')
          ..write('appointmentType: $appointmentType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    appointmentId,
    patientId,
    departmentId,
    status,
    notes,
    checkInTime,
    calledAt,
    consultationStart,
    consultationEnd,
    queuePosition,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    appointmentReason,
    appointmentType,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalQueueEntry &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.appointmentId == this.appointmentId &&
          other.patientId == this.patientId &&
          other.departmentId == this.departmentId &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.checkInTime == this.checkInTime &&
          other.calledAt == this.calledAt &&
          other.consultationStart == this.consultationStart &&
          other.consultationEnd == this.consultationEnd &&
          other.queuePosition == this.queuePosition &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.appointmentReason == this.appointmentReason &&
          other.appointmentType == this.appointmentType);
}

class LocalQueueEntriesCompanion extends UpdateCompanion<LocalQueueEntry> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String?> appointmentId;
  final Value<String?> patientId;
  final Value<String?> departmentId;
  final Value<String> status;
  final Value<String?> notes;
  final Value<DateTime?> checkInTime;
  final Value<DateTime?> calledAt;
  final Value<DateTime?> consultationStart;
  final Value<DateTime?> consultationEnd;
  final Value<int> queuePosition;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> appointmentReason;
  final Value<String?> appointmentType;
  final Value<int> rowid;
  const LocalQueueEntriesCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.appointmentId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.departmentId = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.checkInTime = const Value.absent(),
    this.calledAt = const Value.absent(),
    this.consultationStart = const Value.absent(),
    this.consultationEnd = const Value.absent(),
    this.queuePosition = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.appointmentReason = const Value.absent(),
    this.appointmentType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalQueueEntriesCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    this.appointmentId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.departmentId = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.checkInTime = const Value.absent(),
    this.calledAt = const Value.absent(),
    this.consultationStart = const Value.absent(),
    this.consultationEnd = const Value.absent(),
    this.queuePosition = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.appointmentReason = const Value.absent(),
    this.appointmentType = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<LocalQueueEntry> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? appointmentId,
    Expression<String>? patientId,
    Expression<String>? departmentId,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<DateTime>? checkInTime,
    Expression<DateTime>? calledAt,
    Expression<DateTime>? consultationStart,
    Expression<DateTime>? consultationEnd,
    Expression<int>? queuePosition,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? appointmentReason,
    Expression<String>? appointmentType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (appointmentId != null) 'appointment_id': appointmentId,
      if (patientId != null) 'patient_id': patientId,
      if (departmentId != null) 'department_id': departmentId,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (checkInTime != null) 'check_in_time': checkInTime,
      if (calledAt != null) 'called_at': calledAt,
      if (consultationStart != null) 'consultation_start': consultationStart,
      if (consultationEnd != null) 'consultation_end': consultationEnd,
      if (queuePosition != null) 'queue_position': queuePosition,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (appointmentReason != null) 'appointment_reason': appointmentReason,
      if (appointmentType != null) 'appointment_type': appointmentType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalQueueEntriesCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String?>? appointmentId,
    Value<String?>? patientId,
    Value<String?>? departmentId,
    Value<String>? status,
    Value<String?>? notes,
    Value<DateTime?>? checkInTime,
    Value<DateTime?>? calledAt,
    Value<DateTime?>? consultationStart,
    Value<DateTime?>? consultationEnd,
    Value<int>? queuePosition,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? appointmentReason,
    Value<String?>? appointmentType,
    Value<int>? rowid,
  }) {
    return LocalQueueEntriesCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      appointmentId: appointmentId ?? this.appointmentId,
      patientId: patientId ?? this.patientId,
      departmentId: departmentId ?? this.departmentId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      checkInTime: checkInTime ?? this.checkInTime,
      calledAt: calledAt ?? this.calledAt,
      consultationStart: consultationStart ?? this.consultationStart,
      consultationEnd: consultationEnd ?? this.consultationEnd,
      queuePosition: queuePosition ?? this.queuePosition,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      appointmentReason: appointmentReason ?? this.appointmentReason,
      appointmentType: appointmentType ?? this.appointmentType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (appointmentId.present) {
      map['appointment_id'] = Variable<String>(appointmentId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (departmentId.present) {
      map['department_id'] = Variable<String>(departmentId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (checkInTime.present) {
      map['check_in_time'] = Variable<DateTime>(checkInTime.value);
    }
    if (calledAt.present) {
      map['called_at'] = Variable<DateTime>(calledAt.value);
    }
    if (consultationStart.present) {
      map['consultation_start'] = Variable<DateTime>(consultationStart.value);
    }
    if (consultationEnd.present) {
      map['consultation_end'] = Variable<DateTime>(consultationEnd.value);
    }
    if (queuePosition.present) {
      map['queue_position'] = Variable<int>(queuePosition.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (appointmentReason.present) {
      map['appointment_reason'] = Variable<String>(appointmentReason.value);
    }
    if (appointmentType.present) {
      map['appointment_type'] = Variable<String>(appointmentType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalQueueEntriesCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('appointmentId: $appointmentId, ')
          ..write('patientId: $patientId, ')
          ..write('departmentId: $departmentId, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('checkInTime: $checkInTime, ')
          ..write('calledAt: $calledAt, ')
          ..write('consultationStart: $consultationStart, ')
          ..write('consultationEnd: $consultationEnd, ')
          ..write('queuePosition: $queuePosition, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('appointmentReason: $appointmentReason, ')
          ..write('appointmentType: $appointmentType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalAppointmentsTable extends LocalAppointments
    with TableInfo<$LocalAppointmentsTable, LocalAppointment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAppointmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _departmentIdMeta = const VerificationMeta(
    'departmentId',
  );
  @override
  late final GeneratedColumn<String> departmentId = GeneratedColumn<String>(
    'department_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appointmentTypeMeta = const VerificationMeta(
    'appointmentType',
  );
  @override
  late final GeneratedColumn<String> appointmentType = GeneratedColumn<String>(
    'appointment_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('consultation'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('booked'),
  );
  static const VerificationMeta _checkedInAtMeta = const VerificationMeta(
    'checkedInAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedInAt = GeneratedColumn<DateTime>(
    'checked_in_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancellationReasonMeta =
      const VerificationMeta('cancellationReason');
  @override
  late final GeneratedColumn<String> cancellationReason =
      GeneratedColumn<String>(
        'cancellation_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta(
    'cancelledAt',
  );
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _providerFullNameMeta = const VerificationMeta(
    'providerFullName',
  );
  @override
  late final GeneratedColumn<String> providerFullName = GeneratedColumn<String>(
    'provider_full_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _departmentNameMeta = const VerificationMeta(
    'departmentName',
  );
  @override
  late final GeneratedColumn<String> departmentName = GeneratedColumn<String>(
    'department_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    departmentId,
    providerId,
    scheduledAt,
    reason,
    appointmentType,
    status,
    checkedInAt,
    cancellationReason,
    cancelledAt,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    providerFullName,
    departmentName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_appointments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAppointment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('department_id')) {
      context.handle(
        _departmentIdMeta,
        departmentId.isAcceptableOrUnknown(
          data['department_id']!,
          _departmentIdMeta,
        ),
      );
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('appointment_type')) {
      context.handle(
        _appointmentTypeMeta,
        appointmentType.isAcceptableOrUnknown(
          data['appointment_type']!,
          _appointmentTypeMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('checked_in_at')) {
      context.handle(
        _checkedInAtMeta,
        checkedInAt.isAcceptableOrUnknown(
          data['checked_in_at']!,
          _checkedInAtMeta,
        ),
      );
    }
    if (data.containsKey('cancellation_reason')) {
      context.handle(
        _cancellationReasonMeta,
        cancellationReason.isAcceptableOrUnknown(
          data['cancellation_reason']!,
          _cancellationReasonMeta,
        ),
      );
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
        _cancelledAtMeta,
        cancelledAt.isAcceptableOrUnknown(
          data['cancelled_at']!,
          _cancelledAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('provider_full_name')) {
      context.handle(
        _providerFullNameMeta,
        providerFullName.isAcceptableOrUnknown(
          data['provider_full_name']!,
          _providerFullNameMeta,
        ),
      );
    }
    if (data.containsKey('department_name')) {
      context.handle(
        _departmentNameMeta,
        departmentName.isAcceptableOrUnknown(
          data['department_name']!,
          _departmentNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalAppointment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAppointment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      departmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department_id'],
      ),
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      ),
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      appointmentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appointment_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      checkedInAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_in_at'],
      ),
      cancellationReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancellation_reason'],
      ),
      cancelledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cancelled_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      providerFullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_full_name'],
      ),
      departmentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department_name'],
      ),
    );
  }

  @override
  $LocalAppointmentsTable createAlias(String alias) {
    return $LocalAppointmentsTable(attachedDatabase, alias);
  }
}

class LocalAppointment extends DataClass
    implements Insertable<LocalAppointment> {
  final String id;
  final String? localOnlyId;
  final String patientId;
  final String? departmentId;
  final String? providerId;
  final DateTime? scheduledAt;
  final String? reason;
  final String appointmentType;
  final String status;
  final DateTime? checkedInAt;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? providerFullName;
  final String? departmentName;
  const LocalAppointment({
    required this.id,
    this.localOnlyId,
    required this.patientId,
    this.departmentId,
    this.providerId,
    this.scheduledAt,
    this.reason,
    required this.appointmentType,
    required this.status,
    this.checkedInAt,
    this.cancellationReason,
    this.cancelledAt,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.providerFullName,
    this.departmentName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    map['patient_id'] = Variable<String>(patientId);
    if (!nullToAbsent || departmentId != null) {
      map['department_id'] = Variable<String>(departmentId);
    }
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<String>(providerId);
    }
    if (!nullToAbsent || scheduledAt != null) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['appointment_type'] = Variable<String>(appointmentType);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || checkedInAt != null) {
      map['checked_in_at'] = Variable<DateTime>(checkedInAt);
    }
    if (!nullToAbsent || cancellationReason != null) {
      map['cancellation_reason'] = Variable<String>(cancellationReason);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || providerFullName != null) {
      map['provider_full_name'] = Variable<String>(providerFullName);
    }
    if (!nullToAbsent || departmentName != null) {
      map['department_name'] = Variable<String>(departmentName);
    }
    return map;
  }

  LocalAppointmentsCompanion toCompanion(bool nullToAbsent) {
    return LocalAppointmentsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: Value(patientId),
      departmentId: departmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(departmentId),
      providerId: providerId == null && nullToAbsent
          ? const Value.absent()
          : Value(providerId),
      scheduledAt: scheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledAt),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      appointmentType: Value(appointmentType),
      status: Value(status),
      checkedInAt: checkedInAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkedInAt),
      cancellationReason: cancellationReason == null && nullToAbsent
          ? const Value.absent()
          : Value(cancellationReason),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      providerFullName: providerFullName == null && nullToAbsent
          ? const Value.absent()
          : Value(providerFullName),
      departmentName: departmentName == null && nullToAbsent
          ? const Value.absent()
          : Value(departmentName),
    );
  }

  factory LocalAppointment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAppointment(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String>(json['patientId']),
      departmentId: serializer.fromJson<String?>(json['departmentId']),
      providerId: serializer.fromJson<String?>(json['providerId']),
      scheduledAt: serializer.fromJson<DateTime?>(json['scheduledAt']),
      reason: serializer.fromJson<String?>(json['reason']),
      appointmentType: serializer.fromJson<String>(json['appointmentType']),
      status: serializer.fromJson<String>(json['status']),
      checkedInAt: serializer.fromJson<DateTime?>(json['checkedInAt']),
      cancellationReason: serializer.fromJson<String?>(
        json['cancellationReason'],
      ),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      providerFullName: serializer.fromJson<String?>(json['providerFullName']),
      departmentName: serializer.fromJson<String?>(json['departmentName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String>(patientId),
      'departmentId': serializer.toJson<String?>(departmentId),
      'providerId': serializer.toJson<String?>(providerId),
      'scheduledAt': serializer.toJson<DateTime?>(scheduledAt),
      'reason': serializer.toJson<String?>(reason),
      'appointmentType': serializer.toJson<String>(appointmentType),
      'status': serializer.toJson<String>(status),
      'checkedInAt': serializer.toJson<DateTime?>(checkedInAt),
      'cancellationReason': serializer.toJson<String?>(cancellationReason),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'providerFullName': serializer.toJson<String?>(providerFullName),
      'departmentName': serializer.toJson<String?>(departmentName),
    };
  }

  LocalAppointment copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    String? patientId,
    Value<String?> departmentId = const Value.absent(),
    Value<String?> providerId = const Value.absent(),
    Value<DateTime?> scheduledAt = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    String? appointmentType,
    String? status,
    Value<DateTime?> checkedInAt = const Value.absent(),
    Value<String?> cancellationReason = const Value.absent(),
    Value<DateTime?> cancelledAt = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> providerFullName = const Value.absent(),
    Value<String?> departmentName = const Value.absent(),
  }) => LocalAppointment(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId ?? this.patientId,
    departmentId: departmentId.present ? departmentId.value : this.departmentId,
    providerId: providerId.present ? providerId.value : this.providerId,
    scheduledAt: scheduledAt.present ? scheduledAt.value : this.scheduledAt,
    reason: reason.present ? reason.value : this.reason,
    appointmentType: appointmentType ?? this.appointmentType,
    status: status ?? this.status,
    checkedInAt: checkedInAt.present ? checkedInAt.value : this.checkedInAt,
    cancellationReason: cancellationReason.present
        ? cancellationReason.value
        : this.cancellationReason,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    providerFullName: providerFullName.present
        ? providerFullName.value
        : this.providerFullName,
    departmentName: departmentName.present
        ? departmentName.value
        : this.departmentName,
  );
  LocalAppointment copyWithCompanion(LocalAppointmentsCompanion data) {
    return LocalAppointment(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      departmentId: data.departmentId.present
          ? data.departmentId.value
          : this.departmentId,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      reason: data.reason.present ? data.reason.value : this.reason,
      appointmentType: data.appointmentType.present
          ? data.appointmentType.value
          : this.appointmentType,
      status: data.status.present ? data.status.value : this.status,
      checkedInAt: data.checkedInAt.present
          ? data.checkedInAt.value
          : this.checkedInAt,
      cancellationReason: data.cancellationReason.present
          ? data.cancellationReason.value
          : this.cancellationReason,
      cancelledAt: data.cancelledAt.present
          ? data.cancelledAt.value
          : this.cancelledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      providerFullName: data.providerFullName.present
          ? data.providerFullName.value
          : this.providerFullName,
      departmentName: data.departmentName.present
          ? data.departmentName.value
          : this.departmentName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAppointment(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('departmentId: $departmentId, ')
          ..write('providerId: $providerId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('reason: $reason, ')
          ..write('appointmentType: $appointmentType, ')
          ..write('status: $status, ')
          ..write('checkedInAt: $checkedInAt, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('providerFullName: $providerFullName, ')
          ..write('departmentName: $departmentName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    patientId,
    departmentId,
    providerId,
    scheduledAt,
    reason,
    appointmentType,
    status,
    checkedInAt,
    cancellationReason,
    cancelledAt,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    providerFullName,
    departmentName,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAppointment &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.departmentId == this.departmentId &&
          other.providerId == this.providerId &&
          other.scheduledAt == this.scheduledAt &&
          other.reason == this.reason &&
          other.appointmentType == this.appointmentType &&
          other.status == this.status &&
          other.checkedInAt == this.checkedInAt &&
          other.cancellationReason == this.cancellationReason &&
          other.cancelledAt == this.cancelledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.providerFullName == this.providerFullName &&
          other.departmentName == this.departmentName);
}

class LocalAppointmentsCompanion extends UpdateCompanion<LocalAppointment> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String> patientId;
  final Value<String?> departmentId;
  final Value<String?> providerId;
  final Value<DateTime?> scheduledAt;
  final Value<String?> reason;
  final Value<String> appointmentType;
  final Value<String> status;
  final Value<DateTime?> checkedInAt;
  final Value<String?> cancellationReason;
  final Value<DateTime?> cancelledAt;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> providerFullName;
  final Value<String?> departmentName;
  final Value<int> rowid;
  const LocalAppointmentsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.departmentId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.appointmentType = const Value.absent(),
    this.status = const Value.absent(),
    this.checkedInAt = const Value.absent(),
    this.cancellationReason = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.providerFullName = const Value.absent(),
    this.departmentName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalAppointmentsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    required String patientId,
    this.departmentId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.appointmentType = const Value.absent(),
    this.status = const Value.absent(),
    this.checkedInAt = const Value.absent(),
    this.cancellationReason = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.providerFullName = const Value.absent(),
    this.departmentName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId);
  static Insertable<LocalAppointment> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<String>? departmentId,
    Expression<String>? providerId,
    Expression<DateTime>? scheduledAt,
    Expression<String>? reason,
    Expression<String>? appointmentType,
    Expression<String>? status,
    Expression<DateTime>? checkedInAt,
    Expression<String>? cancellationReason,
    Expression<DateTime>? cancelledAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? providerFullName,
    Expression<String>? departmentName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (departmentId != null) 'department_id': departmentId,
      if (providerId != null) 'provider_id': providerId,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (reason != null) 'reason': reason,
      if (appointmentType != null) 'appointment_type': appointmentType,
      if (status != null) 'status': status,
      if (checkedInAt != null) 'checked_in_at': checkedInAt,
      if (cancellationReason != null) 'cancellation_reason': cancellationReason,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (providerFullName != null) 'provider_full_name': providerFullName,
      if (departmentName != null) 'department_name': departmentName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalAppointmentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String>? patientId,
    Value<String?>? departmentId,
    Value<String?>? providerId,
    Value<DateTime?>? scheduledAt,
    Value<String?>? reason,
    Value<String>? appointmentType,
    Value<String>? status,
    Value<DateTime?>? checkedInAt,
    Value<String?>? cancellationReason,
    Value<DateTime?>? cancelledAt,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? providerFullName,
    Value<String?>? departmentName,
    Value<int>? rowid,
  }) {
    return LocalAppointmentsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      departmentId: departmentId ?? this.departmentId,
      providerId: providerId ?? this.providerId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      reason: reason ?? this.reason,
      appointmentType: appointmentType ?? this.appointmentType,
      status: status ?? this.status,
      checkedInAt: checkedInAt ?? this.checkedInAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      providerFullName: providerFullName ?? this.providerFullName,
      departmentName: departmentName ?? this.departmentName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (departmentId.present) {
      map['department_id'] = Variable<String>(departmentId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (appointmentType.present) {
      map['appointment_type'] = Variable<String>(appointmentType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (checkedInAt.present) {
      map['checked_in_at'] = Variable<DateTime>(checkedInAt.value);
    }
    if (cancellationReason.present) {
      map['cancellation_reason'] = Variable<String>(cancellationReason.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (providerFullName.present) {
      map['provider_full_name'] = Variable<String>(providerFullName.value);
    }
    if (departmentName.present) {
      map['department_name'] = Variable<String>(departmentName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('departmentId: $departmentId, ')
          ..write('providerId: $providerId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('reason: $reason, ')
          ..write('appointmentType: $appointmentType, ')
          ..write('status: $status, ')
          ..write('checkedInAt: $checkedInAt, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('providerFullName: $providerFullName, ')
          ..write('departmentName: $departmentName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalAdmissionsTable extends LocalAdmissions
    with TableInfo<$LocalAdmissionsTable, LocalAdmission> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAdmissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encounterIdMeta = const VerificationMeta(
    'encounterId',
  );
  @override
  late final GeneratedColumn<String> encounterId = GeneratedColumn<String>(
    'encounter_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wardIdMeta = const VerificationMeta('wardId');
  @override
  late final GeneratedColumn<String> wardId = GeneratedColumn<String>(
    'ward_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bedIdMeta = const VerificationMeta('bedId');
  @override
  late final GeneratedColumn<String> bedId = GeneratedColumn<String>(
    'bed_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _admissionTypeMeta = const VerificationMeta(
    'admissionType',
  );
  @override
  late final GeneratedColumn<String> admissionType = GeneratedColumn<String>(
    'admission_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('elective'),
  );
  static const VerificationMeta _admissionDiagnosisMeta =
      const VerificationMeta('admissionDiagnosis');
  @override
  late final GeneratedColumn<String> admissionDiagnosis =
      GeneratedColumn<String>(
        'admission_diagnosis',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _admittingClinicianIdMeta =
      const VerificationMeta('admittingClinicianId');
  @override
  late final GeneratedColumn<String> admittingClinicianId =
      GeneratedColumn<String>(
        'admitting_clinician_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _expectedDischargeDateMeta =
      const VerificationMeta('expectedDischargeDate');
  @override
  late final GeneratedColumn<DateTime> expectedDischargeDate =
      GeneratedColumn<DateTime>(
        'expected_discharge_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _actualDischargeDateMeta =
      const VerificationMeta('actualDischargeDate');
  @override
  late final GeneratedColumn<DateTime> actualDischargeDate =
      GeneratedColumn<DateTime>(
        'actual_discharge_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('admitted'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wardNameMeta = const VerificationMeta(
    'wardName',
  );
  @override
  late final GeneratedColumn<String> wardName = GeneratedColumn<String>(
    'ward_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bedNumberMeta = const VerificationMeta(
    'bedNumber',
  );
  @override
  late final GeneratedColumn<String> bedNumber = GeneratedColumn<String>(
    'bed_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    encounterId,
    wardId,
    bedId,
    admissionType,
    admissionDiagnosis,
    admittingClinicianId,
    expectedDischargeDate,
    actualDischargeDate,
    status,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    wardName,
    bedNumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_admissions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAdmission> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('encounter_id')) {
      context.handle(
        _encounterIdMeta,
        encounterId.isAcceptableOrUnknown(
          data['encounter_id']!,
          _encounterIdMeta,
        ),
      );
    }
    if (data.containsKey('ward_id')) {
      context.handle(
        _wardIdMeta,
        wardId.isAcceptableOrUnknown(data['ward_id']!, _wardIdMeta),
      );
    }
    if (data.containsKey('bed_id')) {
      context.handle(
        _bedIdMeta,
        bedId.isAcceptableOrUnknown(data['bed_id']!, _bedIdMeta),
      );
    }
    if (data.containsKey('admission_type')) {
      context.handle(
        _admissionTypeMeta,
        admissionType.isAcceptableOrUnknown(
          data['admission_type']!,
          _admissionTypeMeta,
        ),
      );
    }
    if (data.containsKey('admission_diagnosis')) {
      context.handle(
        _admissionDiagnosisMeta,
        admissionDiagnosis.isAcceptableOrUnknown(
          data['admission_diagnosis']!,
          _admissionDiagnosisMeta,
        ),
      );
    }
    if (data.containsKey('admitting_clinician_id')) {
      context.handle(
        _admittingClinicianIdMeta,
        admittingClinicianId.isAcceptableOrUnknown(
          data['admitting_clinician_id']!,
          _admittingClinicianIdMeta,
        ),
      );
    }
    if (data.containsKey('expected_discharge_date')) {
      context.handle(
        _expectedDischargeDateMeta,
        expectedDischargeDate.isAcceptableOrUnknown(
          data['expected_discharge_date']!,
          _expectedDischargeDateMeta,
        ),
      );
    }
    if (data.containsKey('actual_discharge_date')) {
      context.handle(
        _actualDischargeDateMeta,
        actualDischargeDate.isAcceptableOrUnknown(
          data['actual_discharge_date']!,
          _actualDischargeDateMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('ward_name')) {
      context.handle(
        _wardNameMeta,
        wardName.isAcceptableOrUnknown(data['ward_name']!, _wardNameMeta),
      );
    }
    if (data.containsKey('bed_number')) {
      context.handle(
        _bedNumberMeta,
        bedNumber.isAcceptableOrUnknown(data['bed_number']!, _bedNumberMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalAdmission map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAdmission(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      encounterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encounter_id'],
      ),
      wardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ward_id'],
      ),
      bedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bed_id'],
      ),
      admissionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admission_type'],
      )!,
      admissionDiagnosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admission_diagnosis'],
      ),
      admittingClinicianId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admitting_clinician_id'],
      ),
      expectedDischargeDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expected_discharge_date'],
      ),
      actualDischargeDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actual_discharge_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      wardName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ward_name'],
      ),
      bedNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bed_number'],
      ),
    );
  }

  @override
  $LocalAdmissionsTable createAlias(String alias) {
    return $LocalAdmissionsTable(attachedDatabase, alias);
  }
}

class LocalAdmission extends DataClass implements Insertable<LocalAdmission> {
  final String id;
  final String? localOnlyId;
  final String patientId;
  final String? encounterId;
  final String? wardId;
  final String? bedId;
  final String admissionType;
  final String? admissionDiagnosis;
  final String? admittingClinicianId;
  final DateTime? expectedDischargeDate;
  final DateTime? actualDischargeDate;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? wardName;
  final String? bedNumber;
  const LocalAdmission({
    required this.id,
    this.localOnlyId,
    required this.patientId,
    this.encounterId,
    this.wardId,
    this.bedId,
    required this.admissionType,
    this.admissionDiagnosis,
    this.admittingClinicianId,
    this.expectedDischargeDate,
    this.actualDischargeDate,
    required this.status,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.wardName,
    this.bedNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    map['patient_id'] = Variable<String>(patientId);
    if (!nullToAbsent || encounterId != null) {
      map['encounter_id'] = Variable<String>(encounterId);
    }
    if (!nullToAbsent || wardId != null) {
      map['ward_id'] = Variable<String>(wardId);
    }
    if (!nullToAbsent || bedId != null) {
      map['bed_id'] = Variable<String>(bedId);
    }
    map['admission_type'] = Variable<String>(admissionType);
    if (!nullToAbsent || admissionDiagnosis != null) {
      map['admission_diagnosis'] = Variable<String>(admissionDiagnosis);
    }
    if (!nullToAbsent || admittingClinicianId != null) {
      map['admitting_clinician_id'] = Variable<String>(admittingClinicianId);
    }
    if (!nullToAbsent || expectedDischargeDate != null) {
      map['expected_discharge_date'] = Variable<DateTime>(
        expectedDischargeDate,
      );
    }
    if (!nullToAbsent || actualDischargeDate != null) {
      map['actual_discharge_date'] = Variable<DateTime>(actualDischargeDate);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || wardName != null) {
      map['ward_name'] = Variable<String>(wardName);
    }
    if (!nullToAbsent || bedNumber != null) {
      map['bed_number'] = Variable<String>(bedNumber);
    }
    return map;
  }

  LocalAdmissionsCompanion toCompanion(bool nullToAbsent) {
    return LocalAdmissionsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: Value(patientId),
      encounterId: encounterId == null && nullToAbsent
          ? const Value.absent()
          : Value(encounterId),
      wardId: wardId == null && nullToAbsent
          ? const Value.absent()
          : Value(wardId),
      bedId: bedId == null && nullToAbsent
          ? const Value.absent()
          : Value(bedId),
      admissionType: Value(admissionType),
      admissionDiagnosis: admissionDiagnosis == null && nullToAbsent
          ? const Value.absent()
          : Value(admissionDiagnosis),
      admittingClinicianId: admittingClinicianId == null && nullToAbsent
          ? const Value.absent()
          : Value(admittingClinicianId),
      expectedDischargeDate: expectedDischargeDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedDischargeDate),
      actualDischargeDate: actualDischargeDate == null && nullToAbsent
          ? const Value.absent()
          : Value(actualDischargeDate),
      status: Value(status),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      wardName: wardName == null && nullToAbsent
          ? const Value.absent()
          : Value(wardName),
      bedNumber: bedNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(bedNumber),
    );
  }

  factory LocalAdmission.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAdmission(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String>(json['patientId']),
      encounterId: serializer.fromJson<String?>(json['encounterId']),
      wardId: serializer.fromJson<String?>(json['wardId']),
      bedId: serializer.fromJson<String?>(json['bedId']),
      admissionType: serializer.fromJson<String>(json['admissionType']),
      admissionDiagnosis: serializer.fromJson<String?>(
        json['admissionDiagnosis'],
      ),
      admittingClinicianId: serializer.fromJson<String?>(
        json['admittingClinicianId'],
      ),
      expectedDischargeDate: serializer.fromJson<DateTime?>(
        json['expectedDischargeDate'],
      ),
      actualDischargeDate: serializer.fromJson<DateTime?>(
        json['actualDischargeDate'],
      ),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      wardName: serializer.fromJson<String?>(json['wardName']),
      bedNumber: serializer.fromJson<String?>(json['bedNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String>(patientId),
      'encounterId': serializer.toJson<String?>(encounterId),
      'wardId': serializer.toJson<String?>(wardId),
      'bedId': serializer.toJson<String?>(bedId),
      'admissionType': serializer.toJson<String>(admissionType),
      'admissionDiagnosis': serializer.toJson<String?>(admissionDiagnosis),
      'admittingClinicianId': serializer.toJson<String?>(admittingClinicianId),
      'expectedDischargeDate': serializer.toJson<DateTime?>(
        expectedDischargeDate,
      ),
      'actualDischargeDate': serializer.toJson<DateTime?>(actualDischargeDate),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'wardName': serializer.toJson<String?>(wardName),
      'bedNumber': serializer.toJson<String?>(bedNumber),
    };
  }

  LocalAdmission copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    String? patientId,
    Value<String?> encounterId = const Value.absent(),
    Value<String?> wardId = const Value.absent(),
    Value<String?> bedId = const Value.absent(),
    String? admissionType,
    Value<String?> admissionDiagnosis = const Value.absent(),
    Value<String?> admittingClinicianId = const Value.absent(),
    Value<DateTime?> expectedDischargeDate = const Value.absent(),
    Value<DateTime?> actualDischargeDate = const Value.absent(),
    String? status,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> wardName = const Value.absent(),
    Value<String?> bedNumber = const Value.absent(),
  }) => LocalAdmission(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId ?? this.patientId,
    encounterId: encounterId.present ? encounterId.value : this.encounterId,
    wardId: wardId.present ? wardId.value : this.wardId,
    bedId: bedId.present ? bedId.value : this.bedId,
    admissionType: admissionType ?? this.admissionType,
    admissionDiagnosis: admissionDiagnosis.present
        ? admissionDiagnosis.value
        : this.admissionDiagnosis,
    admittingClinicianId: admittingClinicianId.present
        ? admittingClinicianId.value
        : this.admittingClinicianId,
    expectedDischargeDate: expectedDischargeDate.present
        ? expectedDischargeDate.value
        : this.expectedDischargeDate,
    actualDischargeDate: actualDischargeDate.present
        ? actualDischargeDate.value
        : this.actualDischargeDate,
    status: status ?? this.status,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    wardName: wardName.present ? wardName.value : this.wardName,
    bedNumber: bedNumber.present ? bedNumber.value : this.bedNumber,
  );
  LocalAdmission copyWithCompanion(LocalAdmissionsCompanion data) {
    return LocalAdmission(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      encounterId: data.encounterId.present
          ? data.encounterId.value
          : this.encounterId,
      wardId: data.wardId.present ? data.wardId.value : this.wardId,
      bedId: data.bedId.present ? data.bedId.value : this.bedId,
      admissionType: data.admissionType.present
          ? data.admissionType.value
          : this.admissionType,
      admissionDiagnosis: data.admissionDiagnosis.present
          ? data.admissionDiagnosis.value
          : this.admissionDiagnosis,
      admittingClinicianId: data.admittingClinicianId.present
          ? data.admittingClinicianId.value
          : this.admittingClinicianId,
      expectedDischargeDate: data.expectedDischargeDate.present
          ? data.expectedDischargeDate.value
          : this.expectedDischargeDate,
      actualDischargeDate: data.actualDischargeDate.present
          ? data.actualDischargeDate.value
          : this.actualDischargeDate,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      wardName: data.wardName.present ? data.wardName.value : this.wardName,
      bedNumber: data.bedNumber.present ? data.bedNumber.value : this.bedNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAdmission(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterId: $encounterId, ')
          ..write('wardId: $wardId, ')
          ..write('bedId: $bedId, ')
          ..write('admissionType: $admissionType, ')
          ..write('admissionDiagnosis: $admissionDiagnosis, ')
          ..write('admittingClinicianId: $admittingClinicianId, ')
          ..write('expectedDischargeDate: $expectedDischargeDate, ')
          ..write('actualDischargeDate: $actualDischargeDate, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('wardName: $wardName, ')
          ..write('bedNumber: $bedNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    patientId,
    encounterId,
    wardId,
    bedId,
    admissionType,
    admissionDiagnosis,
    admittingClinicianId,
    expectedDischargeDate,
    actualDischargeDate,
    status,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    wardName,
    bedNumber,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAdmission &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.encounterId == this.encounterId &&
          other.wardId == this.wardId &&
          other.bedId == this.bedId &&
          other.admissionType == this.admissionType &&
          other.admissionDiagnosis == this.admissionDiagnosis &&
          other.admittingClinicianId == this.admittingClinicianId &&
          other.expectedDischargeDate == this.expectedDischargeDate &&
          other.actualDischargeDate == this.actualDischargeDate &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.wardName == this.wardName &&
          other.bedNumber == this.bedNumber);
}

class LocalAdmissionsCompanion extends UpdateCompanion<LocalAdmission> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String> patientId;
  final Value<String?> encounterId;
  final Value<String?> wardId;
  final Value<String?> bedId;
  final Value<String> admissionType;
  final Value<String?> admissionDiagnosis;
  final Value<String?> admittingClinicianId;
  final Value<DateTime?> expectedDischargeDate;
  final Value<DateTime?> actualDischargeDate;
  final Value<String> status;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> wardName;
  final Value<String?> bedNumber;
  final Value<int> rowid;
  const LocalAdmissionsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.encounterId = const Value.absent(),
    this.wardId = const Value.absent(),
    this.bedId = const Value.absent(),
    this.admissionType = const Value.absent(),
    this.admissionDiagnosis = const Value.absent(),
    this.admittingClinicianId = const Value.absent(),
    this.expectedDischargeDate = const Value.absent(),
    this.actualDischargeDate = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.wardName = const Value.absent(),
    this.bedNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalAdmissionsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    required String patientId,
    this.encounterId = const Value.absent(),
    this.wardId = const Value.absent(),
    this.bedId = const Value.absent(),
    this.admissionType = const Value.absent(),
    this.admissionDiagnosis = const Value.absent(),
    this.admittingClinicianId = const Value.absent(),
    this.expectedDischargeDate = const Value.absent(),
    this.actualDischargeDate = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.wardName = const Value.absent(),
    this.bedNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId);
  static Insertable<LocalAdmission> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<String>? encounterId,
    Expression<String>? wardId,
    Expression<String>? bedId,
    Expression<String>? admissionType,
    Expression<String>? admissionDiagnosis,
    Expression<String>? admittingClinicianId,
    Expression<DateTime>? expectedDischargeDate,
    Expression<DateTime>? actualDischargeDate,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? wardName,
    Expression<String>? bedNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (encounterId != null) 'encounter_id': encounterId,
      if (wardId != null) 'ward_id': wardId,
      if (bedId != null) 'bed_id': bedId,
      if (admissionType != null) 'admission_type': admissionType,
      if (admissionDiagnosis != null) 'admission_diagnosis': admissionDiagnosis,
      if (admittingClinicianId != null)
        'admitting_clinician_id': admittingClinicianId,
      if (expectedDischargeDate != null)
        'expected_discharge_date': expectedDischargeDate,
      if (actualDischargeDate != null)
        'actual_discharge_date': actualDischargeDate,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (wardName != null) 'ward_name': wardName,
      if (bedNumber != null) 'bed_number': bedNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalAdmissionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String>? patientId,
    Value<String?>? encounterId,
    Value<String?>? wardId,
    Value<String?>? bedId,
    Value<String>? admissionType,
    Value<String?>? admissionDiagnosis,
    Value<String?>? admittingClinicianId,
    Value<DateTime?>? expectedDischargeDate,
    Value<DateTime?>? actualDischargeDate,
    Value<String>? status,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? wardName,
    Value<String?>? bedNumber,
    Value<int>? rowid,
  }) {
    return LocalAdmissionsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      encounterId: encounterId ?? this.encounterId,
      wardId: wardId ?? this.wardId,
      bedId: bedId ?? this.bedId,
      admissionType: admissionType ?? this.admissionType,
      admissionDiagnosis: admissionDiagnosis ?? this.admissionDiagnosis,
      admittingClinicianId: admittingClinicianId ?? this.admittingClinicianId,
      expectedDischargeDate:
          expectedDischargeDate ?? this.expectedDischargeDate,
      actualDischargeDate: actualDischargeDate ?? this.actualDischargeDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      wardName: wardName ?? this.wardName,
      bedNumber: bedNumber ?? this.bedNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (encounterId.present) {
      map['encounter_id'] = Variable<String>(encounterId.value);
    }
    if (wardId.present) {
      map['ward_id'] = Variable<String>(wardId.value);
    }
    if (bedId.present) {
      map['bed_id'] = Variable<String>(bedId.value);
    }
    if (admissionType.present) {
      map['admission_type'] = Variable<String>(admissionType.value);
    }
    if (admissionDiagnosis.present) {
      map['admission_diagnosis'] = Variable<String>(admissionDiagnosis.value);
    }
    if (admittingClinicianId.present) {
      map['admitting_clinician_id'] = Variable<String>(
        admittingClinicianId.value,
      );
    }
    if (expectedDischargeDate.present) {
      map['expected_discharge_date'] = Variable<DateTime>(
        expectedDischargeDate.value,
      );
    }
    if (actualDischargeDate.present) {
      map['actual_discharge_date'] = Variable<DateTime>(
        actualDischargeDate.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (wardName.present) {
      map['ward_name'] = Variable<String>(wardName.value);
    }
    if (bedNumber.present) {
      map['bed_number'] = Variable<String>(bedNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAdmissionsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterId: $encounterId, ')
          ..write('wardId: $wardId, ')
          ..write('bedId: $bedId, ')
          ..write('admissionType: $admissionType, ')
          ..write('admissionDiagnosis: $admissionDiagnosis, ')
          ..write('admittingClinicianId: $admittingClinicianId, ')
          ..write('expectedDischargeDate: $expectedDischargeDate, ')
          ..write('actualDischargeDate: $actualDischargeDate, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('wardName: $wardName, ')
          ..write('bedNumber: $bedNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalEmergencyRegistrationsTable extends LocalEmergencyRegistrations
    with
        TableInfo<
          $LocalEmergencyRegistrationsTable,
          LocalEmergencyRegistration
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalEmergencyRegistrationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isUnidentifiedMeta = const VerificationMeta(
    'isUnidentified',
  );
  @override
  late final GeneratedColumn<bool> isUnidentified = GeneratedColumn<bool>(
    'is_unidentified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unidentified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tempNameMeta = const VerificationMeta(
    'tempName',
  );
  @override
  late final GeneratedColumn<String> tempName = GeneratedColumn<String>(
    'temp_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arrivalTimeMeta = const VerificationMeta(
    'arrivalTime',
  );
  @override
  late final GeneratedColumn<DateTime> arrivalTime = GeneratedColumn<DateTime>(
    'arrival_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arrivalModeMeta = const VerificationMeta(
    'arrivalMode',
  );
  @override
  late final GeneratedColumn<String> arrivalMode = GeneratedColumn<String>(
    'arrival_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _presentingEmergencyMeta =
      const VerificationMeta('presentingEmergency');
  @override
  late final GeneratedColumn<String> presentingEmergency =
      GeneratedColumn<String>(
        'presenting_emergency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _triageCategoryMeta = const VerificationMeta(
    'triageCategory',
  );
  @override
  late final GeneratedColumn<String> triageCategory = GeneratedColumn<String>(
    'triage_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('non_urgent'),
  );
  static const VerificationMeta _triageTimeMeta = const VerificationMeta(
    'triageTime',
  );
  @override
  late final GeneratedColumn<DateTime> triageTime = GeneratedColumn<DateTime>(
    'triage_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _systolicBPMeta = const VerificationMeta(
    'systolicBP',
  );
  @override
  late final GeneratedColumn<int> systolicBP = GeneratedColumn<int>(
    'systolic_b_p',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diastolicBPMeta = const VerificationMeta(
    'diastolicBP',
  );
  @override
  late final GeneratedColumn<int> diastolicBP = GeneratedColumn<int>(
    'diastolic_b_p',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heartRateMeta = const VerificationMeta(
    'heartRate',
  );
  @override
  late final GeneratedColumn<int> heartRate = GeneratedColumn<int>(
    'heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _respiratoryRateMeta = const VerificationMeta(
    'respiratoryRate',
  );
  @override
  late final GeneratedColumn<int> respiratoryRate = GeneratedColumn<int>(
    'respiratory_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temperatureMeta = const VerificationMeta(
    'temperature',
  );
  @override
  late final GeneratedColumn<double> temperature = GeneratedColumn<double>(
    'temperature',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spO2Meta = const VerificationMeta('spO2');
  @override
  late final GeneratedColumn<double> spO2 = GeneratedColumn<double>(
    'sp_o2',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consciousnessLevelMeta =
      const VerificationMeta('consciousnessLevel');
  @override
  late final GeneratedColumn<String> consciousnessLevel =
      GeneratedColumn<String>(
        'consciousness_level',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _painScoreMeta = const VerificationMeta(
    'painScore',
  );
  @override
  late final GeneratedColumn<int> painScore = GeneratedColumn<int>(
    'pain_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeTimeMeta = const VerificationMeta(
    'outcomeTime',
  );
  @override
  late final GeneratedColumn<DateTime> outcomeTime = GeneratedColumn<DateTime>(
    'outcome_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _triagedByNameMeta = const VerificationMeta(
    'triagedByName',
  );
  @override
  late final GeneratedColumn<String> triagedByName = GeneratedColumn<String>(
    'triaged_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _triagedByEmployeeNoMeta =
      const VerificationMeta('triagedByEmployeeNo');
  @override
  late final GeneratedColumn<String> triagedByEmployeeNo =
      GeneratedColumn<String>(
        'triaged_by_employee_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    isUnidentified,
    tempName,
    arrivalTime,
    arrivalMode,
    presentingEmergency,
    triageCategory,
    triageTime,
    systolicBP,
    diastolicBP,
    heartRate,
    respiratoryRate,
    temperature,
    spO2,
    consciousnessLevel,
    painScore,
    outcome,
    outcomeTime,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    triagedByName,
    triagedByEmployeeNo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_emergency_registrations';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalEmergencyRegistration> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    }
    if (data.containsKey('is_unidentified')) {
      context.handle(
        _isUnidentifiedMeta,
        isUnidentified.isAcceptableOrUnknown(
          data['is_unidentified']!,
          _isUnidentifiedMeta,
        ),
      );
    }
    if (data.containsKey('temp_name')) {
      context.handle(
        _tempNameMeta,
        tempName.isAcceptableOrUnknown(data['temp_name']!, _tempNameMeta),
      );
    }
    if (data.containsKey('arrival_time')) {
      context.handle(
        _arrivalTimeMeta,
        arrivalTime.isAcceptableOrUnknown(
          data['arrival_time']!,
          _arrivalTimeMeta,
        ),
      );
    }
    if (data.containsKey('arrival_mode')) {
      context.handle(
        _arrivalModeMeta,
        arrivalMode.isAcceptableOrUnknown(
          data['arrival_mode']!,
          _arrivalModeMeta,
        ),
      );
    }
    if (data.containsKey('presenting_emergency')) {
      context.handle(
        _presentingEmergencyMeta,
        presentingEmergency.isAcceptableOrUnknown(
          data['presenting_emergency']!,
          _presentingEmergencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentingEmergencyMeta);
    }
    if (data.containsKey('triage_category')) {
      context.handle(
        _triageCategoryMeta,
        triageCategory.isAcceptableOrUnknown(
          data['triage_category']!,
          _triageCategoryMeta,
        ),
      );
    }
    if (data.containsKey('triage_time')) {
      context.handle(
        _triageTimeMeta,
        triageTime.isAcceptableOrUnknown(data['triage_time']!, _triageTimeMeta),
      );
    }
    if (data.containsKey('systolic_b_p')) {
      context.handle(
        _systolicBPMeta,
        systolicBP.isAcceptableOrUnknown(
          data['systolic_b_p']!,
          _systolicBPMeta,
        ),
      );
    }
    if (data.containsKey('diastolic_b_p')) {
      context.handle(
        _diastolicBPMeta,
        diastolicBP.isAcceptableOrUnknown(
          data['diastolic_b_p']!,
          _diastolicBPMeta,
        ),
      );
    }
    if (data.containsKey('heart_rate')) {
      context.handle(
        _heartRateMeta,
        heartRate.isAcceptableOrUnknown(data['heart_rate']!, _heartRateMeta),
      );
    }
    if (data.containsKey('respiratory_rate')) {
      context.handle(
        _respiratoryRateMeta,
        respiratoryRate.isAcceptableOrUnknown(
          data['respiratory_rate']!,
          _respiratoryRateMeta,
        ),
      );
    }
    if (data.containsKey('temperature')) {
      context.handle(
        _temperatureMeta,
        temperature.isAcceptableOrUnknown(
          data['temperature']!,
          _temperatureMeta,
        ),
      );
    }
    if (data.containsKey('sp_o2')) {
      context.handle(
        _spO2Meta,
        spO2.isAcceptableOrUnknown(data['sp_o2']!, _spO2Meta),
      );
    }
    if (data.containsKey('consciousness_level')) {
      context.handle(
        _consciousnessLevelMeta,
        consciousnessLevel.isAcceptableOrUnknown(
          data['consciousness_level']!,
          _consciousnessLevelMeta,
        ),
      );
    }
    if (data.containsKey('pain_score')) {
      context.handle(
        _painScoreMeta,
        painScore.isAcceptableOrUnknown(data['pain_score']!, _painScoreMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('outcome_time')) {
      context.handle(
        _outcomeTimeMeta,
        outcomeTime.isAcceptableOrUnknown(
          data['outcome_time']!,
          _outcomeTimeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('triaged_by_name')) {
      context.handle(
        _triagedByNameMeta,
        triagedByName.isAcceptableOrUnknown(
          data['triaged_by_name']!,
          _triagedByNameMeta,
        ),
      );
    }
    if (data.containsKey('triaged_by_employee_no')) {
      context.handle(
        _triagedByEmployeeNoMeta,
        triagedByEmployeeNo.isAcceptableOrUnknown(
          data['triaged_by_employee_no']!,
          _triagedByEmployeeNoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalEmergencyRegistration map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalEmergencyRegistration(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      ),
      isUnidentified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unidentified'],
      )!,
      tempName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temp_name'],
      ),
      arrivalTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}arrival_time'],
      ),
      arrivalMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arrival_mode'],
      ),
      presentingEmergency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presenting_emergency'],
      )!,
      triageCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}triage_category'],
      )!,
      triageTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}triage_time'],
      ),
      systolicBP: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}systolic_b_p'],
      ),
      diastolicBP: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diastolic_b_p'],
      ),
      heartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heart_rate'],
      ),
      respiratoryRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}respiratory_rate'],
      ),
      temperature: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature'],
      ),
      spO2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sp_o2'],
      ),
      consciousnessLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consciousness_level'],
      ),
      painScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pain_score'],
      ),
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      outcomeTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}outcome_time'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      triagedByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}triaged_by_name'],
      ),
      triagedByEmployeeNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}triaged_by_employee_no'],
      ),
    );
  }

  @override
  $LocalEmergencyRegistrationsTable createAlias(String alias) {
    return $LocalEmergencyRegistrationsTable(attachedDatabase, alias);
  }
}

class LocalEmergencyRegistration extends DataClass
    implements Insertable<LocalEmergencyRegistration> {
  final String id;
  final String? localOnlyId;
  final String? patientId;
  final bool isUnidentified;
  final String? tempName;
  final DateTime? arrivalTime;
  final String? arrivalMode;
  final String presentingEmergency;
  final String triageCategory;
  final DateTime? triageTime;
  final int? systolicBP;
  final int? diastolicBP;
  final int? heartRate;
  final int? respiratoryRate;
  final double? temperature;
  final double? spO2;
  final String? consciousnessLevel;
  final int? painScore;
  final String? outcome;
  final DateTime? outcomeTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? triagedByName;
  final String? triagedByEmployeeNo;
  const LocalEmergencyRegistration({
    required this.id,
    this.localOnlyId,
    this.patientId,
    required this.isUnidentified,
    this.tempName,
    this.arrivalTime,
    this.arrivalMode,
    required this.presentingEmergency,
    required this.triageCategory,
    this.triageTime,
    this.systolicBP,
    this.diastolicBP,
    this.heartRate,
    this.respiratoryRate,
    this.temperature,
    this.spO2,
    this.consciousnessLevel,
    this.painScore,
    this.outcome,
    this.outcomeTime,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.triagedByName,
    this.triagedByEmployeeNo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    if (!nullToAbsent || patientId != null) {
      map['patient_id'] = Variable<String>(patientId);
    }
    map['is_unidentified'] = Variable<bool>(isUnidentified);
    if (!nullToAbsent || tempName != null) {
      map['temp_name'] = Variable<String>(tempName);
    }
    if (!nullToAbsent || arrivalTime != null) {
      map['arrival_time'] = Variable<DateTime>(arrivalTime);
    }
    if (!nullToAbsent || arrivalMode != null) {
      map['arrival_mode'] = Variable<String>(arrivalMode);
    }
    map['presenting_emergency'] = Variable<String>(presentingEmergency);
    map['triage_category'] = Variable<String>(triageCategory);
    if (!nullToAbsent || triageTime != null) {
      map['triage_time'] = Variable<DateTime>(triageTime);
    }
    if (!nullToAbsent || systolicBP != null) {
      map['systolic_b_p'] = Variable<int>(systolicBP);
    }
    if (!nullToAbsent || diastolicBP != null) {
      map['diastolic_b_p'] = Variable<int>(diastolicBP);
    }
    if (!nullToAbsent || heartRate != null) {
      map['heart_rate'] = Variable<int>(heartRate);
    }
    if (!nullToAbsent || respiratoryRate != null) {
      map['respiratory_rate'] = Variable<int>(respiratoryRate);
    }
    if (!nullToAbsent || temperature != null) {
      map['temperature'] = Variable<double>(temperature);
    }
    if (!nullToAbsent || spO2 != null) {
      map['sp_o2'] = Variable<double>(spO2);
    }
    if (!nullToAbsent || consciousnessLevel != null) {
      map['consciousness_level'] = Variable<String>(consciousnessLevel);
    }
    if (!nullToAbsent || painScore != null) {
      map['pain_score'] = Variable<int>(painScore);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || outcomeTime != null) {
      map['outcome_time'] = Variable<DateTime>(outcomeTime);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || triagedByName != null) {
      map['triaged_by_name'] = Variable<String>(triagedByName);
    }
    if (!nullToAbsent || triagedByEmployeeNo != null) {
      map['triaged_by_employee_no'] = Variable<String>(triagedByEmployeeNo);
    }
    return map;
  }

  LocalEmergencyRegistrationsCompanion toCompanion(bool nullToAbsent) {
    return LocalEmergencyRegistrationsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: patientId == null && nullToAbsent
          ? const Value.absent()
          : Value(patientId),
      isUnidentified: Value(isUnidentified),
      tempName: tempName == null && nullToAbsent
          ? const Value.absent()
          : Value(tempName),
      arrivalTime: arrivalTime == null && nullToAbsent
          ? const Value.absent()
          : Value(arrivalTime),
      arrivalMode: arrivalMode == null && nullToAbsent
          ? const Value.absent()
          : Value(arrivalMode),
      presentingEmergency: Value(presentingEmergency),
      triageCategory: Value(triageCategory),
      triageTime: triageTime == null && nullToAbsent
          ? const Value.absent()
          : Value(triageTime),
      systolicBP: systolicBP == null && nullToAbsent
          ? const Value.absent()
          : Value(systolicBP),
      diastolicBP: diastolicBP == null && nullToAbsent
          ? const Value.absent()
          : Value(diastolicBP),
      heartRate: heartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRate),
      respiratoryRate: respiratoryRate == null && nullToAbsent
          ? const Value.absent()
          : Value(respiratoryRate),
      temperature: temperature == null && nullToAbsent
          ? const Value.absent()
          : Value(temperature),
      spO2: spO2 == null && nullToAbsent ? const Value.absent() : Value(spO2),
      consciousnessLevel: consciousnessLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(consciousnessLevel),
      painScore: painScore == null && nullToAbsent
          ? const Value.absent()
          : Value(painScore),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      outcomeTime: outcomeTime == null && nullToAbsent
          ? const Value.absent()
          : Value(outcomeTime),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      triagedByName: triagedByName == null && nullToAbsent
          ? const Value.absent()
          : Value(triagedByName),
      triagedByEmployeeNo: triagedByEmployeeNo == null && nullToAbsent
          ? const Value.absent()
          : Value(triagedByEmployeeNo),
    );
  }

  factory LocalEmergencyRegistration.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalEmergencyRegistration(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String?>(json['patientId']),
      isUnidentified: serializer.fromJson<bool>(json['isUnidentified']),
      tempName: serializer.fromJson<String?>(json['tempName']),
      arrivalTime: serializer.fromJson<DateTime?>(json['arrivalTime']),
      arrivalMode: serializer.fromJson<String?>(json['arrivalMode']),
      presentingEmergency: serializer.fromJson<String>(
        json['presentingEmergency'],
      ),
      triageCategory: serializer.fromJson<String>(json['triageCategory']),
      triageTime: serializer.fromJson<DateTime?>(json['triageTime']),
      systolicBP: serializer.fromJson<int?>(json['systolicBP']),
      diastolicBP: serializer.fromJson<int?>(json['diastolicBP']),
      heartRate: serializer.fromJson<int?>(json['heartRate']),
      respiratoryRate: serializer.fromJson<int?>(json['respiratoryRate']),
      temperature: serializer.fromJson<double?>(json['temperature']),
      spO2: serializer.fromJson<double?>(json['spO2']),
      consciousnessLevel: serializer.fromJson<String?>(
        json['consciousnessLevel'],
      ),
      painScore: serializer.fromJson<int?>(json['painScore']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      outcomeTime: serializer.fromJson<DateTime?>(json['outcomeTime']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      triagedByName: serializer.fromJson<String?>(json['triagedByName']),
      triagedByEmployeeNo: serializer.fromJson<String?>(
        json['triagedByEmployeeNo'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String?>(patientId),
      'isUnidentified': serializer.toJson<bool>(isUnidentified),
      'tempName': serializer.toJson<String?>(tempName),
      'arrivalTime': serializer.toJson<DateTime?>(arrivalTime),
      'arrivalMode': serializer.toJson<String?>(arrivalMode),
      'presentingEmergency': serializer.toJson<String>(presentingEmergency),
      'triageCategory': serializer.toJson<String>(triageCategory),
      'triageTime': serializer.toJson<DateTime?>(triageTime),
      'systolicBP': serializer.toJson<int?>(systolicBP),
      'diastolicBP': serializer.toJson<int?>(diastolicBP),
      'heartRate': serializer.toJson<int?>(heartRate),
      'respiratoryRate': serializer.toJson<int?>(respiratoryRate),
      'temperature': serializer.toJson<double?>(temperature),
      'spO2': serializer.toJson<double?>(spO2),
      'consciousnessLevel': serializer.toJson<String?>(consciousnessLevel),
      'painScore': serializer.toJson<int?>(painScore),
      'outcome': serializer.toJson<String?>(outcome),
      'outcomeTime': serializer.toJson<DateTime?>(outcomeTime),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'triagedByName': serializer.toJson<String?>(triagedByName),
      'triagedByEmployeeNo': serializer.toJson<String?>(triagedByEmployeeNo),
    };
  }

  LocalEmergencyRegistration copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    Value<String?> patientId = const Value.absent(),
    bool? isUnidentified,
    Value<String?> tempName = const Value.absent(),
    Value<DateTime?> arrivalTime = const Value.absent(),
    Value<String?> arrivalMode = const Value.absent(),
    String? presentingEmergency,
    String? triageCategory,
    Value<DateTime?> triageTime = const Value.absent(),
    Value<int?> systolicBP = const Value.absent(),
    Value<int?> diastolicBP = const Value.absent(),
    Value<int?> heartRate = const Value.absent(),
    Value<int?> respiratoryRate = const Value.absent(),
    Value<double?> temperature = const Value.absent(),
    Value<double?> spO2 = const Value.absent(),
    Value<String?> consciousnessLevel = const Value.absent(),
    Value<int?> painScore = const Value.absent(),
    Value<String?> outcome = const Value.absent(),
    Value<DateTime?> outcomeTime = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> triagedByName = const Value.absent(),
    Value<String?> triagedByEmployeeNo = const Value.absent(),
  }) => LocalEmergencyRegistration(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId.present ? patientId.value : this.patientId,
    isUnidentified: isUnidentified ?? this.isUnidentified,
    tempName: tempName.present ? tempName.value : this.tempName,
    arrivalTime: arrivalTime.present ? arrivalTime.value : this.arrivalTime,
    arrivalMode: arrivalMode.present ? arrivalMode.value : this.arrivalMode,
    presentingEmergency: presentingEmergency ?? this.presentingEmergency,
    triageCategory: triageCategory ?? this.triageCategory,
    triageTime: triageTime.present ? triageTime.value : this.triageTime,
    systolicBP: systolicBP.present ? systolicBP.value : this.systolicBP,
    diastolicBP: diastolicBP.present ? diastolicBP.value : this.diastolicBP,
    heartRate: heartRate.present ? heartRate.value : this.heartRate,
    respiratoryRate: respiratoryRate.present
        ? respiratoryRate.value
        : this.respiratoryRate,
    temperature: temperature.present ? temperature.value : this.temperature,
    spO2: spO2.present ? spO2.value : this.spO2,
    consciousnessLevel: consciousnessLevel.present
        ? consciousnessLevel.value
        : this.consciousnessLevel,
    painScore: painScore.present ? painScore.value : this.painScore,
    outcome: outcome.present ? outcome.value : this.outcome,
    outcomeTime: outcomeTime.present ? outcomeTime.value : this.outcomeTime,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    triagedByName: triagedByName.present
        ? triagedByName.value
        : this.triagedByName,
    triagedByEmployeeNo: triagedByEmployeeNo.present
        ? triagedByEmployeeNo.value
        : this.triagedByEmployeeNo,
  );
  LocalEmergencyRegistration copyWithCompanion(
    LocalEmergencyRegistrationsCompanion data,
  ) {
    return LocalEmergencyRegistration(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      isUnidentified: data.isUnidentified.present
          ? data.isUnidentified.value
          : this.isUnidentified,
      tempName: data.tempName.present ? data.tempName.value : this.tempName,
      arrivalTime: data.arrivalTime.present
          ? data.arrivalTime.value
          : this.arrivalTime,
      arrivalMode: data.arrivalMode.present
          ? data.arrivalMode.value
          : this.arrivalMode,
      presentingEmergency: data.presentingEmergency.present
          ? data.presentingEmergency.value
          : this.presentingEmergency,
      triageCategory: data.triageCategory.present
          ? data.triageCategory.value
          : this.triageCategory,
      triageTime: data.triageTime.present
          ? data.triageTime.value
          : this.triageTime,
      systolicBP: data.systolicBP.present
          ? data.systolicBP.value
          : this.systolicBP,
      diastolicBP: data.diastolicBP.present
          ? data.diastolicBP.value
          : this.diastolicBP,
      heartRate: data.heartRate.present ? data.heartRate.value : this.heartRate,
      respiratoryRate: data.respiratoryRate.present
          ? data.respiratoryRate.value
          : this.respiratoryRate,
      temperature: data.temperature.present
          ? data.temperature.value
          : this.temperature,
      spO2: data.spO2.present ? data.spO2.value : this.spO2,
      consciousnessLevel: data.consciousnessLevel.present
          ? data.consciousnessLevel.value
          : this.consciousnessLevel,
      painScore: data.painScore.present ? data.painScore.value : this.painScore,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      outcomeTime: data.outcomeTime.present
          ? data.outcomeTime.value
          : this.outcomeTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      triagedByName: data.triagedByName.present
          ? data.triagedByName.value
          : this.triagedByName,
      triagedByEmployeeNo: data.triagedByEmployeeNo.present
          ? data.triagedByEmployeeNo.value
          : this.triagedByEmployeeNo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalEmergencyRegistration(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('isUnidentified: $isUnidentified, ')
          ..write('tempName: $tempName, ')
          ..write('arrivalTime: $arrivalTime, ')
          ..write('arrivalMode: $arrivalMode, ')
          ..write('presentingEmergency: $presentingEmergency, ')
          ..write('triageCategory: $triageCategory, ')
          ..write('triageTime: $triageTime, ')
          ..write('systolicBP: $systolicBP, ')
          ..write('diastolicBP: $diastolicBP, ')
          ..write('heartRate: $heartRate, ')
          ..write('respiratoryRate: $respiratoryRate, ')
          ..write('temperature: $temperature, ')
          ..write('spO2: $spO2, ')
          ..write('consciousnessLevel: $consciousnessLevel, ')
          ..write('painScore: $painScore, ')
          ..write('outcome: $outcome, ')
          ..write('outcomeTime: $outcomeTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('triagedByName: $triagedByName, ')
          ..write('triagedByEmployeeNo: $triagedByEmployeeNo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    patientId,
    isUnidentified,
    tempName,
    arrivalTime,
    arrivalMode,
    presentingEmergency,
    triageCategory,
    triageTime,
    systolicBP,
    diastolicBP,
    heartRate,
    respiratoryRate,
    temperature,
    spO2,
    consciousnessLevel,
    painScore,
    outcome,
    outcomeTime,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    triagedByName,
    triagedByEmployeeNo,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalEmergencyRegistration &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.isUnidentified == this.isUnidentified &&
          other.tempName == this.tempName &&
          other.arrivalTime == this.arrivalTime &&
          other.arrivalMode == this.arrivalMode &&
          other.presentingEmergency == this.presentingEmergency &&
          other.triageCategory == this.triageCategory &&
          other.triageTime == this.triageTime &&
          other.systolicBP == this.systolicBP &&
          other.diastolicBP == this.diastolicBP &&
          other.heartRate == this.heartRate &&
          other.respiratoryRate == this.respiratoryRate &&
          other.temperature == this.temperature &&
          other.spO2 == this.spO2 &&
          other.consciousnessLevel == this.consciousnessLevel &&
          other.painScore == this.painScore &&
          other.outcome == this.outcome &&
          other.outcomeTime == this.outcomeTime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.triagedByName == this.triagedByName &&
          other.triagedByEmployeeNo == this.triagedByEmployeeNo);
}

class LocalEmergencyRegistrationsCompanion
    extends UpdateCompanion<LocalEmergencyRegistration> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String?> patientId;
  final Value<bool> isUnidentified;
  final Value<String?> tempName;
  final Value<DateTime?> arrivalTime;
  final Value<String?> arrivalMode;
  final Value<String> presentingEmergency;
  final Value<String> triageCategory;
  final Value<DateTime?> triageTime;
  final Value<int?> systolicBP;
  final Value<int?> diastolicBP;
  final Value<int?> heartRate;
  final Value<int?> respiratoryRate;
  final Value<double?> temperature;
  final Value<double?> spO2;
  final Value<String?> consciousnessLevel;
  final Value<int?> painScore;
  final Value<String?> outcome;
  final Value<DateTime?> outcomeTime;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> triagedByName;
  final Value<String?> triagedByEmployeeNo;
  final Value<int> rowid;
  const LocalEmergencyRegistrationsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.isUnidentified = const Value.absent(),
    this.tempName = const Value.absent(),
    this.arrivalTime = const Value.absent(),
    this.arrivalMode = const Value.absent(),
    this.presentingEmergency = const Value.absent(),
    this.triageCategory = const Value.absent(),
    this.triageTime = const Value.absent(),
    this.systolicBP = const Value.absent(),
    this.diastolicBP = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.respiratoryRate = const Value.absent(),
    this.temperature = const Value.absent(),
    this.spO2 = const Value.absent(),
    this.consciousnessLevel = const Value.absent(),
    this.painScore = const Value.absent(),
    this.outcome = const Value.absent(),
    this.outcomeTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.triagedByName = const Value.absent(),
    this.triagedByEmployeeNo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalEmergencyRegistrationsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.isUnidentified = const Value.absent(),
    this.tempName = const Value.absent(),
    this.arrivalTime = const Value.absent(),
    this.arrivalMode = const Value.absent(),
    required String presentingEmergency,
    this.triageCategory = const Value.absent(),
    this.triageTime = const Value.absent(),
    this.systolicBP = const Value.absent(),
    this.diastolicBP = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.respiratoryRate = const Value.absent(),
    this.temperature = const Value.absent(),
    this.spO2 = const Value.absent(),
    this.consciousnessLevel = const Value.absent(),
    this.painScore = const Value.absent(),
    this.outcome = const Value.absent(),
    this.outcomeTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.triagedByName = const Value.absent(),
    this.triagedByEmployeeNo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       presentingEmergency = Value(presentingEmergency);
  static Insertable<LocalEmergencyRegistration> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<bool>? isUnidentified,
    Expression<String>? tempName,
    Expression<DateTime>? arrivalTime,
    Expression<String>? arrivalMode,
    Expression<String>? presentingEmergency,
    Expression<String>? triageCategory,
    Expression<DateTime>? triageTime,
    Expression<int>? systolicBP,
    Expression<int>? diastolicBP,
    Expression<int>? heartRate,
    Expression<int>? respiratoryRate,
    Expression<double>? temperature,
    Expression<double>? spO2,
    Expression<String>? consciousnessLevel,
    Expression<int>? painScore,
    Expression<String>? outcome,
    Expression<DateTime>? outcomeTime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? triagedByName,
    Expression<String>? triagedByEmployeeNo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (isUnidentified != null) 'is_unidentified': isUnidentified,
      if (tempName != null) 'temp_name': tempName,
      if (arrivalTime != null) 'arrival_time': arrivalTime,
      if (arrivalMode != null) 'arrival_mode': arrivalMode,
      if (presentingEmergency != null)
        'presenting_emergency': presentingEmergency,
      if (triageCategory != null) 'triage_category': triageCategory,
      if (triageTime != null) 'triage_time': triageTime,
      if (systolicBP != null) 'systolic_b_p': systolicBP,
      if (diastolicBP != null) 'diastolic_b_p': diastolicBP,
      if (heartRate != null) 'heart_rate': heartRate,
      if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
      if (temperature != null) 'temperature': temperature,
      if (spO2 != null) 'sp_o2': spO2,
      if (consciousnessLevel != null) 'consciousness_level': consciousnessLevel,
      if (painScore != null) 'pain_score': painScore,
      if (outcome != null) 'outcome': outcome,
      if (outcomeTime != null) 'outcome_time': outcomeTime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (triagedByName != null) 'triaged_by_name': triagedByName,
      if (triagedByEmployeeNo != null)
        'triaged_by_employee_no': triagedByEmployeeNo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalEmergencyRegistrationsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String?>? patientId,
    Value<bool>? isUnidentified,
    Value<String?>? tempName,
    Value<DateTime?>? arrivalTime,
    Value<String?>? arrivalMode,
    Value<String>? presentingEmergency,
    Value<String>? triageCategory,
    Value<DateTime?>? triageTime,
    Value<int?>? systolicBP,
    Value<int?>? diastolicBP,
    Value<int?>? heartRate,
    Value<int?>? respiratoryRate,
    Value<double?>? temperature,
    Value<double?>? spO2,
    Value<String?>? consciousnessLevel,
    Value<int?>? painScore,
    Value<String?>? outcome,
    Value<DateTime?>? outcomeTime,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? triagedByName,
    Value<String?>? triagedByEmployeeNo,
    Value<int>? rowid,
  }) {
    return LocalEmergencyRegistrationsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      isUnidentified: isUnidentified ?? this.isUnidentified,
      tempName: tempName ?? this.tempName,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      arrivalMode: arrivalMode ?? this.arrivalMode,
      presentingEmergency: presentingEmergency ?? this.presentingEmergency,
      triageCategory: triageCategory ?? this.triageCategory,
      triageTime: triageTime ?? this.triageTime,
      systolicBP: systolicBP ?? this.systolicBP,
      diastolicBP: diastolicBP ?? this.diastolicBP,
      heartRate: heartRate ?? this.heartRate,
      respiratoryRate: respiratoryRate ?? this.respiratoryRate,
      temperature: temperature ?? this.temperature,
      spO2: spO2 ?? this.spO2,
      consciousnessLevel: consciousnessLevel ?? this.consciousnessLevel,
      painScore: painScore ?? this.painScore,
      outcome: outcome ?? this.outcome,
      outcomeTime: outcomeTime ?? this.outcomeTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      triagedByName: triagedByName ?? this.triagedByName,
      triagedByEmployeeNo: triagedByEmployeeNo ?? this.triagedByEmployeeNo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (isUnidentified.present) {
      map['is_unidentified'] = Variable<bool>(isUnidentified.value);
    }
    if (tempName.present) {
      map['temp_name'] = Variable<String>(tempName.value);
    }
    if (arrivalTime.present) {
      map['arrival_time'] = Variable<DateTime>(arrivalTime.value);
    }
    if (arrivalMode.present) {
      map['arrival_mode'] = Variable<String>(arrivalMode.value);
    }
    if (presentingEmergency.present) {
      map['presenting_emergency'] = Variable<String>(presentingEmergency.value);
    }
    if (triageCategory.present) {
      map['triage_category'] = Variable<String>(triageCategory.value);
    }
    if (triageTime.present) {
      map['triage_time'] = Variable<DateTime>(triageTime.value);
    }
    if (systolicBP.present) {
      map['systolic_b_p'] = Variable<int>(systolicBP.value);
    }
    if (diastolicBP.present) {
      map['diastolic_b_p'] = Variable<int>(diastolicBP.value);
    }
    if (heartRate.present) {
      map['heart_rate'] = Variable<int>(heartRate.value);
    }
    if (respiratoryRate.present) {
      map['respiratory_rate'] = Variable<int>(respiratoryRate.value);
    }
    if (temperature.present) {
      map['temperature'] = Variable<double>(temperature.value);
    }
    if (spO2.present) {
      map['sp_o2'] = Variable<double>(spO2.value);
    }
    if (consciousnessLevel.present) {
      map['consciousness_level'] = Variable<String>(consciousnessLevel.value);
    }
    if (painScore.present) {
      map['pain_score'] = Variable<int>(painScore.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (outcomeTime.present) {
      map['outcome_time'] = Variable<DateTime>(outcomeTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (triagedByName.present) {
      map['triaged_by_name'] = Variable<String>(triagedByName.value);
    }
    if (triagedByEmployeeNo.present) {
      map['triaged_by_employee_no'] = Variable<String>(
        triagedByEmployeeNo.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalEmergencyRegistrationsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('isUnidentified: $isUnidentified, ')
          ..write('tempName: $tempName, ')
          ..write('arrivalTime: $arrivalTime, ')
          ..write('arrivalMode: $arrivalMode, ')
          ..write('presentingEmergency: $presentingEmergency, ')
          ..write('triageCategory: $triageCategory, ')
          ..write('triageTime: $triageTime, ')
          ..write('systolicBP: $systolicBP, ')
          ..write('diastolicBP: $diastolicBP, ')
          ..write('heartRate: $heartRate, ')
          ..write('respiratoryRate: $respiratoryRate, ')
          ..write('temperature: $temperature, ')
          ..write('spO2: $spO2, ')
          ..write('consciousnessLevel: $consciousnessLevel, ')
          ..write('painScore: $painScore, ')
          ..write('outcome: $outcome, ')
          ..write('outcomeTime: $outcomeTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('triagedByName: $triagedByName, ')
          ..write('triagedByEmployeeNo: $triagedByEmployeeNo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalIcuAdmissionsTable extends LocalIcuAdmissions
    with TableInfo<$LocalIcuAdmissionsTable, LocalIcuAdmission> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalIcuAdmissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _admissionIdMeta = const VerificationMeta(
    'admissionId',
  );
  @override
  late final GeneratedColumn<String> admissionId = GeneratedColumn<String>(
    'admission_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _icuTypeMeta = const VerificationMeta(
    'icuType',
  );
  @override
  late final GeneratedColumn<String> icuType = GeneratedColumn<String>(
    'icu_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('icu'),
  );
  static const VerificationMeta _admissionReasonMeta = const VerificationMeta(
    'admissionReason',
  );
  @override
  late final GeneratedColumn<String> admissionReason = GeneratedColumn<String>(
    'admission_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _apacheScoreMeta = const VerificationMeta(
    'apacheScore',
  );
  @override
  late final GeneratedColumn<int> apacheScore = GeneratedColumn<int>(
    'apache_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sofaScoreMeta = const VerificationMeta(
    'sofaScore',
  );
  @override
  late final GeneratedColumn<int> sofaScore = GeneratedColumn<int>(
    'sofa_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ventilatedMeta = const VerificationMeta(
    'ventilated',
  );
  @override
  late final GeneratedColumn<bool> ventilated = GeneratedColumn<bool>(
    'ventilated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ventilated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ventilationModeMeta = const VerificationMeta(
    'ventilationMode',
  );
  @override
  late final GeneratedColumn<String> ventilationMode = GeneratedColumn<String>(
    'ventilation_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fio2Meta = const VerificationMeta('fio2');
  @override
  late final GeneratedColumn<double> fio2 = GeneratedColumn<double>(
    'fio2',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _peepMeta = const VerificationMeta('peep');
  @override
  late final GeneratedColumn<double> peep = GeneratedColumn<double>(
    'peep',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onVasopressorsMeta = const VerificationMeta(
    'onVasopressors',
  );
  @override
  late final GeneratedColumn<bool> onVasopressors = GeneratedColumn<bool>(
    'on_vasopressors',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("on_vasopressors" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _vasopressorDetailsMeta =
      const VerificationMeta('vasopressorDetails');
  @override
  late final GeneratedColumn<String> vasopressorDetails =
      GeneratedColumn<String>(
        'vasopressor_details',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _onRenalSupportMeta = const VerificationMeta(
    'onRenalSupport',
  );
  @override
  late final GeneratedColumn<bool> onRenalSupport = GeneratedColumn<bool>(
    'on_renal_support',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("on_renal_support" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _renalSupportDetailsMeta =
      const VerificationMeta('renalSupportDetails');
  @override
  late final GeneratedColumn<String> renalSupportDetails =
      GeneratedColumn<String>(
        'renal_support_details',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sedationScoreMeta = const VerificationMeta(
    'sedationScore',
  );
  @override
  late final GeneratedColumn<String> sedationScore = GeneratedColumn<String>(
    'sedation_score',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sepsisAlertMeta = const VerificationMeta(
    'sepsisAlert',
  );
  @override
  late final GeneratedColumn<bool> sepsisAlert = GeneratedColumn<bool>(
    'sepsis_alert',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sepsis_alert" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _admittedAtMeta = const VerificationMeta(
    'admittedAt',
  );
  @override
  late final GeneratedColumn<DateTime> admittedAt = GeneratedColumn<DateTime>(
    'admitted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dischargedAtMeta = const VerificationMeta(
    'dischargedAt',
  );
  @override
  late final GeneratedColumn<DateTime> dischargedAt = GeneratedColumn<DateTime>(
    'discharged_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dischargeDestinationMeta =
      const VerificationMeta('dischargeDestination');
  @override
  late final GeneratedColumn<String> dischargeDestination =
      GeneratedColumn<String>(
        'discharge_destination',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wardNameMeta = const VerificationMeta(
    'wardName',
  );
  @override
  late final GeneratedColumn<String> wardName = GeneratedColumn<String>(
    'ward_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bedNumberMeta = const VerificationMeta(
    'bedNumber',
  );
  @override
  late final GeneratedColumn<String> bedNumber = GeneratedColumn<String>(
    'bed_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _admittedByNameMeta = const VerificationMeta(
    'admittedByName',
  );
  @override
  late final GeneratedColumn<String> admittedByName = GeneratedColumn<String>(
    'admitted_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _admittedByEmployeeNoMeta =
      const VerificationMeta('admittedByEmployeeNo');
  @override
  late final GeneratedColumn<String> admittedByEmployeeNo =
      GeneratedColumn<String>(
        'admitted_by_employee_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    admissionId,
    icuType,
    admissionReason,
    apacheScore,
    sofaScore,
    ventilated,
    ventilationMode,
    fio2,
    peep,
    onVasopressors,
    vasopressorDetails,
    onRenalSupport,
    renalSupportDetails,
    sedationScore,
    sepsisAlert,
    admittedAt,
    dischargedAt,
    dischargeDestination,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    wardName,
    bedNumber,
    admittedByName,
    admittedByEmployeeNo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_icu_admissions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalIcuAdmission> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('admission_id')) {
      context.handle(
        _admissionIdMeta,
        admissionId.isAcceptableOrUnknown(
          data['admission_id']!,
          _admissionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_admissionIdMeta);
    }
    if (data.containsKey('icu_type')) {
      context.handle(
        _icuTypeMeta,
        icuType.isAcceptableOrUnknown(data['icu_type']!, _icuTypeMeta),
      );
    }
    if (data.containsKey('admission_reason')) {
      context.handle(
        _admissionReasonMeta,
        admissionReason.isAcceptableOrUnknown(
          data['admission_reason']!,
          _admissionReasonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_admissionReasonMeta);
    }
    if (data.containsKey('apache_score')) {
      context.handle(
        _apacheScoreMeta,
        apacheScore.isAcceptableOrUnknown(
          data['apache_score']!,
          _apacheScoreMeta,
        ),
      );
    }
    if (data.containsKey('sofa_score')) {
      context.handle(
        _sofaScoreMeta,
        sofaScore.isAcceptableOrUnknown(data['sofa_score']!, _sofaScoreMeta),
      );
    }
    if (data.containsKey('ventilated')) {
      context.handle(
        _ventilatedMeta,
        ventilated.isAcceptableOrUnknown(data['ventilated']!, _ventilatedMeta),
      );
    }
    if (data.containsKey('ventilation_mode')) {
      context.handle(
        _ventilationModeMeta,
        ventilationMode.isAcceptableOrUnknown(
          data['ventilation_mode']!,
          _ventilationModeMeta,
        ),
      );
    }
    if (data.containsKey('fio2')) {
      context.handle(
        _fio2Meta,
        fio2.isAcceptableOrUnknown(data['fio2']!, _fio2Meta),
      );
    }
    if (data.containsKey('peep')) {
      context.handle(
        _peepMeta,
        peep.isAcceptableOrUnknown(data['peep']!, _peepMeta),
      );
    }
    if (data.containsKey('on_vasopressors')) {
      context.handle(
        _onVasopressorsMeta,
        onVasopressors.isAcceptableOrUnknown(
          data['on_vasopressors']!,
          _onVasopressorsMeta,
        ),
      );
    }
    if (data.containsKey('vasopressor_details')) {
      context.handle(
        _vasopressorDetailsMeta,
        vasopressorDetails.isAcceptableOrUnknown(
          data['vasopressor_details']!,
          _vasopressorDetailsMeta,
        ),
      );
    }
    if (data.containsKey('on_renal_support')) {
      context.handle(
        _onRenalSupportMeta,
        onRenalSupport.isAcceptableOrUnknown(
          data['on_renal_support']!,
          _onRenalSupportMeta,
        ),
      );
    }
    if (data.containsKey('renal_support_details')) {
      context.handle(
        _renalSupportDetailsMeta,
        renalSupportDetails.isAcceptableOrUnknown(
          data['renal_support_details']!,
          _renalSupportDetailsMeta,
        ),
      );
    }
    if (data.containsKey('sedation_score')) {
      context.handle(
        _sedationScoreMeta,
        sedationScore.isAcceptableOrUnknown(
          data['sedation_score']!,
          _sedationScoreMeta,
        ),
      );
    }
    if (data.containsKey('sepsis_alert')) {
      context.handle(
        _sepsisAlertMeta,
        sepsisAlert.isAcceptableOrUnknown(
          data['sepsis_alert']!,
          _sepsisAlertMeta,
        ),
      );
    }
    if (data.containsKey('admitted_at')) {
      context.handle(
        _admittedAtMeta,
        admittedAt.isAcceptableOrUnknown(data['admitted_at']!, _admittedAtMeta),
      );
    }
    if (data.containsKey('discharged_at')) {
      context.handle(
        _dischargedAtMeta,
        dischargedAt.isAcceptableOrUnknown(
          data['discharged_at']!,
          _dischargedAtMeta,
        ),
      );
    }
    if (data.containsKey('discharge_destination')) {
      context.handle(
        _dischargeDestinationMeta,
        dischargeDestination.isAcceptableOrUnknown(
          data['discharge_destination']!,
          _dischargeDestinationMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('ward_name')) {
      context.handle(
        _wardNameMeta,
        wardName.isAcceptableOrUnknown(data['ward_name']!, _wardNameMeta),
      );
    }
    if (data.containsKey('bed_number')) {
      context.handle(
        _bedNumberMeta,
        bedNumber.isAcceptableOrUnknown(data['bed_number']!, _bedNumberMeta),
      );
    }
    if (data.containsKey('admitted_by_name')) {
      context.handle(
        _admittedByNameMeta,
        admittedByName.isAcceptableOrUnknown(
          data['admitted_by_name']!,
          _admittedByNameMeta,
        ),
      );
    }
    if (data.containsKey('admitted_by_employee_no')) {
      context.handle(
        _admittedByEmployeeNoMeta,
        admittedByEmployeeNo.isAcceptableOrUnknown(
          data['admitted_by_employee_no']!,
          _admittedByEmployeeNoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalIcuAdmission map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalIcuAdmission(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      admissionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admission_id'],
      )!,
      icuType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icu_type'],
      )!,
      admissionReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admission_reason'],
      )!,
      apacheScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}apache_score'],
      ),
      sofaScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sofa_score'],
      ),
      ventilated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ventilated'],
      )!,
      ventilationMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ventilation_mode'],
      ),
      fio2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fio2'],
      ),
      peep: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peep'],
      ),
      onVasopressors: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}on_vasopressors'],
      )!,
      vasopressorDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vasopressor_details'],
      ),
      onRenalSupport: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}on_renal_support'],
      )!,
      renalSupportDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}renal_support_details'],
      ),
      sedationScore: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sedation_score'],
      ),
      sepsisAlert: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sepsis_alert'],
      )!,
      admittedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}admitted_at'],
      ),
      dischargedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}discharged_at'],
      ),
      dischargeDestination: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discharge_destination'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      wardName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ward_name'],
      ),
      bedNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bed_number'],
      ),
      admittedByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admitted_by_name'],
      ),
      admittedByEmployeeNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admitted_by_employee_no'],
      ),
    );
  }

  @override
  $LocalIcuAdmissionsTable createAlias(String alias) {
    return $LocalIcuAdmissionsTable(attachedDatabase, alias);
  }
}

class LocalIcuAdmission extends DataClass
    implements Insertable<LocalIcuAdmission> {
  final String id;
  final String? localOnlyId;
  final String patientId;
  final String admissionId;
  final String icuType;
  final String admissionReason;
  final int? apacheScore;
  final int? sofaScore;
  final bool ventilated;
  final String? ventilationMode;
  final double? fio2;
  final double? peep;
  final bool onVasopressors;
  final String? vasopressorDetails;
  final bool onRenalSupport;
  final String? renalSupportDetails;
  final String? sedationScore;
  final bool sepsisAlert;
  final DateTime? admittedAt;
  final DateTime? dischargedAt;
  final String? dischargeDestination;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? wardName;
  final String? bedNumber;
  final String? admittedByName;
  final String? admittedByEmployeeNo;
  const LocalIcuAdmission({
    required this.id,
    this.localOnlyId,
    required this.patientId,
    required this.admissionId,
    required this.icuType,
    required this.admissionReason,
    this.apacheScore,
    this.sofaScore,
    required this.ventilated,
    this.ventilationMode,
    this.fio2,
    this.peep,
    required this.onVasopressors,
    this.vasopressorDetails,
    required this.onRenalSupport,
    this.renalSupportDetails,
    this.sedationScore,
    required this.sepsisAlert,
    this.admittedAt,
    this.dischargedAt,
    this.dischargeDestination,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.wardName,
    this.bedNumber,
    this.admittedByName,
    this.admittedByEmployeeNo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    map['patient_id'] = Variable<String>(patientId);
    map['admission_id'] = Variable<String>(admissionId);
    map['icu_type'] = Variable<String>(icuType);
    map['admission_reason'] = Variable<String>(admissionReason);
    if (!nullToAbsent || apacheScore != null) {
      map['apache_score'] = Variable<int>(apacheScore);
    }
    if (!nullToAbsent || sofaScore != null) {
      map['sofa_score'] = Variable<int>(sofaScore);
    }
    map['ventilated'] = Variable<bool>(ventilated);
    if (!nullToAbsent || ventilationMode != null) {
      map['ventilation_mode'] = Variable<String>(ventilationMode);
    }
    if (!nullToAbsent || fio2 != null) {
      map['fio2'] = Variable<double>(fio2);
    }
    if (!nullToAbsent || peep != null) {
      map['peep'] = Variable<double>(peep);
    }
    map['on_vasopressors'] = Variable<bool>(onVasopressors);
    if (!nullToAbsent || vasopressorDetails != null) {
      map['vasopressor_details'] = Variable<String>(vasopressorDetails);
    }
    map['on_renal_support'] = Variable<bool>(onRenalSupport);
    if (!nullToAbsent || renalSupportDetails != null) {
      map['renal_support_details'] = Variable<String>(renalSupportDetails);
    }
    if (!nullToAbsent || sedationScore != null) {
      map['sedation_score'] = Variable<String>(sedationScore);
    }
    map['sepsis_alert'] = Variable<bool>(sepsisAlert);
    if (!nullToAbsent || admittedAt != null) {
      map['admitted_at'] = Variable<DateTime>(admittedAt);
    }
    if (!nullToAbsent || dischargedAt != null) {
      map['discharged_at'] = Variable<DateTime>(dischargedAt);
    }
    if (!nullToAbsent || dischargeDestination != null) {
      map['discharge_destination'] = Variable<String>(dischargeDestination);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || wardName != null) {
      map['ward_name'] = Variable<String>(wardName);
    }
    if (!nullToAbsent || bedNumber != null) {
      map['bed_number'] = Variable<String>(bedNumber);
    }
    if (!nullToAbsent || admittedByName != null) {
      map['admitted_by_name'] = Variable<String>(admittedByName);
    }
    if (!nullToAbsent || admittedByEmployeeNo != null) {
      map['admitted_by_employee_no'] = Variable<String>(admittedByEmployeeNo);
    }
    return map;
  }

  LocalIcuAdmissionsCompanion toCompanion(bool nullToAbsent) {
    return LocalIcuAdmissionsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: Value(patientId),
      admissionId: Value(admissionId),
      icuType: Value(icuType),
      admissionReason: Value(admissionReason),
      apacheScore: apacheScore == null && nullToAbsent
          ? const Value.absent()
          : Value(apacheScore),
      sofaScore: sofaScore == null && nullToAbsent
          ? const Value.absent()
          : Value(sofaScore),
      ventilated: Value(ventilated),
      ventilationMode: ventilationMode == null && nullToAbsent
          ? const Value.absent()
          : Value(ventilationMode),
      fio2: fio2 == null && nullToAbsent ? const Value.absent() : Value(fio2),
      peep: peep == null && nullToAbsent ? const Value.absent() : Value(peep),
      onVasopressors: Value(onVasopressors),
      vasopressorDetails: vasopressorDetails == null && nullToAbsent
          ? const Value.absent()
          : Value(vasopressorDetails),
      onRenalSupport: Value(onRenalSupport),
      renalSupportDetails: renalSupportDetails == null && nullToAbsent
          ? const Value.absent()
          : Value(renalSupportDetails),
      sedationScore: sedationScore == null && nullToAbsent
          ? const Value.absent()
          : Value(sedationScore),
      sepsisAlert: Value(sepsisAlert),
      admittedAt: admittedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(admittedAt),
      dischargedAt: dischargedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dischargedAt),
      dischargeDestination: dischargeDestination == null && nullToAbsent
          ? const Value.absent()
          : Value(dischargeDestination),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      wardName: wardName == null && nullToAbsent
          ? const Value.absent()
          : Value(wardName),
      bedNumber: bedNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(bedNumber),
      admittedByName: admittedByName == null && nullToAbsent
          ? const Value.absent()
          : Value(admittedByName),
      admittedByEmployeeNo: admittedByEmployeeNo == null && nullToAbsent
          ? const Value.absent()
          : Value(admittedByEmployeeNo),
    );
  }

  factory LocalIcuAdmission.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalIcuAdmission(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String>(json['patientId']),
      admissionId: serializer.fromJson<String>(json['admissionId']),
      icuType: serializer.fromJson<String>(json['icuType']),
      admissionReason: serializer.fromJson<String>(json['admissionReason']),
      apacheScore: serializer.fromJson<int?>(json['apacheScore']),
      sofaScore: serializer.fromJson<int?>(json['sofaScore']),
      ventilated: serializer.fromJson<bool>(json['ventilated']),
      ventilationMode: serializer.fromJson<String?>(json['ventilationMode']),
      fio2: serializer.fromJson<double?>(json['fio2']),
      peep: serializer.fromJson<double?>(json['peep']),
      onVasopressors: serializer.fromJson<bool>(json['onVasopressors']),
      vasopressorDetails: serializer.fromJson<String?>(
        json['vasopressorDetails'],
      ),
      onRenalSupport: serializer.fromJson<bool>(json['onRenalSupport']),
      renalSupportDetails: serializer.fromJson<String?>(
        json['renalSupportDetails'],
      ),
      sedationScore: serializer.fromJson<String?>(json['sedationScore']),
      sepsisAlert: serializer.fromJson<bool>(json['sepsisAlert']),
      admittedAt: serializer.fromJson<DateTime?>(json['admittedAt']),
      dischargedAt: serializer.fromJson<DateTime?>(json['dischargedAt']),
      dischargeDestination: serializer.fromJson<String?>(
        json['dischargeDestination'],
      ),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      wardName: serializer.fromJson<String?>(json['wardName']),
      bedNumber: serializer.fromJson<String?>(json['bedNumber']),
      admittedByName: serializer.fromJson<String?>(json['admittedByName']),
      admittedByEmployeeNo: serializer.fromJson<String?>(
        json['admittedByEmployeeNo'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String>(patientId),
      'admissionId': serializer.toJson<String>(admissionId),
      'icuType': serializer.toJson<String>(icuType),
      'admissionReason': serializer.toJson<String>(admissionReason),
      'apacheScore': serializer.toJson<int?>(apacheScore),
      'sofaScore': serializer.toJson<int?>(sofaScore),
      'ventilated': serializer.toJson<bool>(ventilated),
      'ventilationMode': serializer.toJson<String?>(ventilationMode),
      'fio2': serializer.toJson<double?>(fio2),
      'peep': serializer.toJson<double?>(peep),
      'onVasopressors': serializer.toJson<bool>(onVasopressors),
      'vasopressorDetails': serializer.toJson<String?>(vasopressorDetails),
      'onRenalSupport': serializer.toJson<bool>(onRenalSupport),
      'renalSupportDetails': serializer.toJson<String?>(renalSupportDetails),
      'sedationScore': serializer.toJson<String?>(sedationScore),
      'sepsisAlert': serializer.toJson<bool>(sepsisAlert),
      'admittedAt': serializer.toJson<DateTime?>(admittedAt),
      'dischargedAt': serializer.toJson<DateTime?>(dischargedAt),
      'dischargeDestination': serializer.toJson<String?>(dischargeDestination),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'wardName': serializer.toJson<String?>(wardName),
      'bedNumber': serializer.toJson<String?>(bedNumber),
      'admittedByName': serializer.toJson<String?>(admittedByName),
      'admittedByEmployeeNo': serializer.toJson<String?>(admittedByEmployeeNo),
    };
  }

  LocalIcuAdmission copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    String? patientId,
    String? admissionId,
    String? icuType,
    String? admissionReason,
    Value<int?> apacheScore = const Value.absent(),
    Value<int?> sofaScore = const Value.absent(),
    bool? ventilated,
    Value<String?> ventilationMode = const Value.absent(),
    Value<double?> fio2 = const Value.absent(),
    Value<double?> peep = const Value.absent(),
    bool? onVasopressors,
    Value<String?> vasopressorDetails = const Value.absent(),
    bool? onRenalSupport,
    Value<String?> renalSupportDetails = const Value.absent(),
    Value<String?> sedationScore = const Value.absent(),
    bool? sepsisAlert,
    Value<DateTime?> admittedAt = const Value.absent(),
    Value<DateTime?> dischargedAt = const Value.absent(),
    Value<String?> dischargeDestination = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> wardName = const Value.absent(),
    Value<String?> bedNumber = const Value.absent(),
    Value<String?> admittedByName = const Value.absent(),
    Value<String?> admittedByEmployeeNo = const Value.absent(),
  }) => LocalIcuAdmission(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId ?? this.patientId,
    admissionId: admissionId ?? this.admissionId,
    icuType: icuType ?? this.icuType,
    admissionReason: admissionReason ?? this.admissionReason,
    apacheScore: apacheScore.present ? apacheScore.value : this.apacheScore,
    sofaScore: sofaScore.present ? sofaScore.value : this.sofaScore,
    ventilated: ventilated ?? this.ventilated,
    ventilationMode: ventilationMode.present
        ? ventilationMode.value
        : this.ventilationMode,
    fio2: fio2.present ? fio2.value : this.fio2,
    peep: peep.present ? peep.value : this.peep,
    onVasopressors: onVasopressors ?? this.onVasopressors,
    vasopressorDetails: vasopressorDetails.present
        ? vasopressorDetails.value
        : this.vasopressorDetails,
    onRenalSupport: onRenalSupport ?? this.onRenalSupport,
    renalSupportDetails: renalSupportDetails.present
        ? renalSupportDetails.value
        : this.renalSupportDetails,
    sedationScore: sedationScore.present
        ? sedationScore.value
        : this.sedationScore,
    sepsisAlert: sepsisAlert ?? this.sepsisAlert,
    admittedAt: admittedAt.present ? admittedAt.value : this.admittedAt,
    dischargedAt: dischargedAt.present ? dischargedAt.value : this.dischargedAt,
    dischargeDestination: dischargeDestination.present
        ? dischargeDestination.value
        : this.dischargeDestination,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    wardName: wardName.present ? wardName.value : this.wardName,
    bedNumber: bedNumber.present ? bedNumber.value : this.bedNumber,
    admittedByName: admittedByName.present
        ? admittedByName.value
        : this.admittedByName,
    admittedByEmployeeNo: admittedByEmployeeNo.present
        ? admittedByEmployeeNo.value
        : this.admittedByEmployeeNo,
  );
  LocalIcuAdmission copyWithCompanion(LocalIcuAdmissionsCompanion data) {
    return LocalIcuAdmission(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      admissionId: data.admissionId.present
          ? data.admissionId.value
          : this.admissionId,
      icuType: data.icuType.present ? data.icuType.value : this.icuType,
      admissionReason: data.admissionReason.present
          ? data.admissionReason.value
          : this.admissionReason,
      apacheScore: data.apacheScore.present
          ? data.apacheScore.value
          : this.apacheScore,
      sofaScore: data.sofaScore.present ? data.sofaScore.value : this.sofaScore,
      ventilated: data.ventilated.present
          ? data.ventilated.value
          : this.ventilated,
      ventilationMode: data.ventilationMode.present
          ? data.ventilationMode.value
          : this.ventilationMode,
      fio2: data.fio2.present ? data.fio2.value : this.fio2,
      peep: data.peep.present ? data.peep.value : this.peep,
      onVasopressors: data.onVasopressors.present
          ? data.onVasopressors.value
          : this.onVasopressors,
      vasopressorDetails: data.vasopressorDetails.present
          ? data.vasopressorDetails.value
          : this.vasopressorDetails,
      onRenalSupport: data.onRenalSupport.present
          ? data.onRenalSupport.value
          : this.onRenalSupport,
      renalSupportDetails: data.renalSupportDetails.present
          ? data.renalSupportDetails.value
          : this.renalSupportDetails,
      sedationScore: data.sedationScore.present
          ? data.sedationScore.value
          : this.sedationScore,
      sepsisAlert: data.sepsisAlert.present
          ? data.sepsisAlert.value
          : this.sepsisAlert,
      admittedAt: data.admittedAt.present
          ? data.admittedAt.value
          : this.admittedAt,
      dischargedAt: data.dischargedAt.present
          ? data.dischargedAt.value
          : this.dischargedAt,
      dischargeDestination: data.dischargeDestination.present
          ? data.dischargeDestination.value
          : this.dischargeDestination,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      wardName: data.wardName.present ? data.wardName.value : this.wardName,
      bedNumber: data.bedNumber.present ? data.bedNumber.value : this.bedNumber,
      admittedByName: data.admittedByName.present
          ? data.admittedByName.value
          : this.admittedByName,
      admittedByEmployeeNo: data.admittedByEmployeeNo.present
          ? data.admittedByEmployeeNo.value
          : this.admittedByEmployeeNo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalIcuAdmission(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('admissionId: $admissionId, ')
          ..write('icuType: $icuType, ')
          ..write('admissionReason: $admissionReason, ')
          ..write('apacheScore: $apacheScore, ')
          ..write('sofaScore: $sofaScore, ')
          ..write('ventilated: $ventilated, ')
          ..write('ventilationMode: $ventilationMode, ')
          ..write('fio2: $fio2, ')
          ..write('peep: $peep, ')
          ..write('onVasopressors: $onVasopressors, ')
          ..write('vasopressorDetails: $vasopressorDetails, ')
          ..write('onRenalSupport: $onRenalSupport, ')
          ..write('renalSupportDetails: $renalSupportDetails, ')
          ..write('sedationScore: $sedationScore, ')
          ..write('sepsisAlert: $sepsisAlert, ')
          ..write('admittedAt: $admittedAt, ')
          ..write('dischargedAt: $dischargedAt, ')
          ..write('dischargeDestination: $dischargeDestination, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('wardName: $wardName, ')
          ..write('bedNumber: $bedNumber, ')
          ..write('admittedByName: $admittedByName, ')
          ..write('admittedByEmployeeNo: $admittedByEmployeeNo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    patientId,
    admissionId,
    icuType,
    admissionReason,
    apacheScore,
    sofaScore,
    ventilated,
    ventilationMode,
    fio2,
    peep,
    onVasopressors,
    vasopressorDetails,
    onRenalSupport,
    renalSupportDetails,
    sedationScore,
    sepsisAlert,
    admittedAt,
    dischargedAt,
    dischargeDestination,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    wardName,
    bedNumber,
    admittedByName,
    admittedByEmployeeNo,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalIcuAdmission &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.admissionId == this.admissionId &&
          other.icuType == this.icuType &&
          other.admissionReason == this.admissionReason &&
          other.apacheScore == this.apacheScore &&
          other.sofaScore == this.sofaScore &&
          other.ventilated == this.ventilated &&
          other.ventilationMode == this.ventilationMode &&
          other.fio2 == this.fio2 &&
          other.peep == this.peep &&
          other.onVasopressors == this.onVasopressors &&
          other.vasopressorDetails == this.vasopressorDetails &&
          other.onRenalSupport == this.onRenalSupport &&
          other.renalSupportDetails == this.renalSupportDetails &&
          other.sedationScore == this.sedationScore &&
          other.sepsisAlert == this.sepsisAlert &&
          other.admittedAt == this.admittedAt &&
          other.dischargedAt == this.dischargedAt &&
          other.dischargeDestination == this.dischargeDestination &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.wardName == this.wardName &&
          other.bedNumber == this.bedNumber &&
          other.admittedByName == this.admittedByName &&
          other.admittedByEmployeeNo == this.admittedByEmployeeNo);
}

class LocalIcuAdmissionsCompanion extends UpdateCompanion<LocalIcuAdmission> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String> patientId;
  final Value<String> admissionId;
  final Value<String> icuType;
  final Value<String> admissionReason;
  final Value<int?> apacheScore;
  final Value<int?> sofaScore;
  final Value<bool> ventilated;
  final Value<String?> ventilationMode;
  final Value<double?> fio2;
  final Value<double?> peep;
  final Value<bool> onVasopressors;
  final Value<String?> vasopressorDetails;
  final Value<bool> onRenalSupport;
  final Value<String?> renalSupportDetails;
  final Value<String?> sedationScore;
  final Value<bool> sepsisAlert;
  final Value<DateTime?> admittedAt;
  final Value<DateTime?> dischargedAt;
  final Value<String?> dischargeDestination;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> wardName;
  final Value<String?> bedNumber;
  final Value<String?> admittedByName;
  final Value<String?> admittedByEmployeeNo;
  final Value<int> rowid;
  const LocalIcuAdmissionsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.admissionId = const Value.absent(),
    this.icuType = const Value.absent(),
    this.admissionReason = const Value.absent(),
    this.apacheScore = const Value.absent(),
    this.sofaScore = const Value.absent(),
    this.ventilated = const Value.absent(),
    this.ventilationMode = const Value.absent(),
    this.fio2 = const Value.absent(),
    this.peep = const Value.absent(),
    this.onVasopressors = const Value.absent(),
    this.vasopressorDetails = const Value.absent(),
    this.onRenalSupport = const Value.absent(),
    this.renalSupportDetails = const Value.absent(),
    this.sedationScore = const Value.absent(),
    this.sepsisAlert = const Value.absent(),
    this.admittedAt = const Value.absent(),
    this.dischargedAt = const Value.absent(),
    this.dischargeDestination = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.wardName = const Value.absent(),
    this.bedNumber = const Value.absent(),
    this.admittedByName = const Value.absent(),
    this.admittedByEmployeeNo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalIcuAdmissionsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    required String patientId,
    required String admissionId,
    this.icuType = const Value.absent(),
    required String admissionReason,
    this.apacheScore = const Value.absent(),
    this.sofaScore = const Value.absent(),
    this.ventilated = const Value.absent(),
    this.ventilationMode = const Value.absent(),
    this.fio2 = const Value.absent(),
    this.peep = const Value.absent(),
    this.onVasopressors = const Value.absent(),
    this.vasopressorDetails = const Value.absent(),
    this.onRenalSupport = const Value.absent(),
    this.renalSupportDetails = const Value.absent(),
    this.sedationScore = const Value.absent(),
    this.sepsisAlert = const Value.absent(),
    this.admittedAt = const Value.absent(),
    this.dischargedAt = const Value.absent(),
    this.dischargeDestination = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.wardName = const Value.absent(),
    this.bedNumber = const Value.absent(),
    this.admittedByName = const Value.absent(),
    this.admittedByEmployeeNo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId),
       admissionId = Value(admissionId),
       admissionReason = Value(admissionReason);
  static Insertable<LocalIcuAdmission> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<String>? admissionId,
    Expression<String>? icuType,
    Expression<String>? admissionReason,
    Expression<int>? apacheScore,
    Expression<int>? sofaScore,
    Expression<bool>? ventilated,
    Expression<String>? ventilationMode,
    Expression<double>? fio2,
    Expression<double>? peep,
    Expression<bool>? onVasopressors,
    Expression<String>? vasopressorDetails,
    Expression<bool>? onRenalSupport,
    Expression<String>? renalSupportDetails,
    Expression<String>? sedationScore,
    Expression<bool>? sepsisAlert,
    Expression<DateTime>? admittedAt,
    Expression<DateTime>? dischargedAt,
    Expression<String>? dischargeDestination,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? wardName,
    Expression<String>? bedNumber,
    Expression<String>? admittedByName,
    Expression<String>? admittedByEmployeeNo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (admissionId != null) 'admission_id': admissionId,
      if (icuType != null) 'icu_type': icuType,
      if (admissionReason != null) 'admission_reason': admissionReason,
      if (apacheScore != null) 'apache_score': apacheScore,
      if (sofaScore != null) 'sofa_score': sofaScore,
      if (ventilated != null) 'ventilated': ventilated,
      if (ventilationMode != null) 'ventilation_mode': ventilationMode,
      if (fio2 != null) 'fio2': fio2,
      if (peep != null) 'peep': peep,
      if (onVasopressors != null) 'on_vasopressors': onVasopressors,
      if (vasopressorDetails != null) 'vasopressor_details': vasopressorDetails,
      if (onRenalSupport != null) 'on_renal_support': onRenalSupport,
      if (renalSupportDetails != null)
        'renal_support_details': renalSupportDetails,
      if (sedationScore != null) 'sedation_score': sedationScore,
      if (sepsisAlert != null) 'sepsis_alert': sepsisAlert,
      if (admittedAt != null) 'admitted_at': admittedAt,
      if (dischargedAt != null) 'discharged_at': dischargedAt,
      if (dischargeDestination != null)
        'discharge_destination': dischargeDestination,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (wardName != null) 'ward_name': wardName,
      if (bedNumber != null) 'bed_number': bedNumber,
      if (admittedByName != null) 'admitted_by_name': admittedByName,
      if (admittedByEmployeeNo != null)
        'admitted_by_employee_no': admittedByEmployeeNo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalIcuAdmissionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String>? patientId,
    Value<String>? admissionId,
    Value<String>? icuType,
    Value<String>? admissionReason,
    Value<int?>? apacheScore,
    Value<int?>? sofaScore,
    Value<bool>? ventilated,
    Value<String?>? ventilationMode,
    Value<double?>? fio2,
    Value<double?>? peep,
    Value<bool>? onVasopressors,
    Value<String?>? vasopressorDetails,
    Value<bool>? onRenalSupport,
    Value<String?>? renalSupportDetails,
    Value<String?>? sedationScore,
    Value<bool>? sepsisAlert,
    Value<DateTime?>? admittedAt,
    Value<DateTime?>? dischargedAt,
    Value<String?>? dischargeDestination,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? wardName,
    Value<String?>? bedNumber,
    Value<String?>? admittedByName,
    Value<String?>? admittedByEmployeeNo,
    Value<int>? rowid,
  }) {
    return LocalIcuAdmissionsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      admissionId: admissionId ?? this.admissionId,
      icuType: icuType ?? this.icuType,
      admissionReason: admissionReason ?? this.admissionReason,
      apacheScore: apacheScore ?? this.apacheScore,
      sofaScore: sofaScore ?? this.sofaScore,
      ventilated: ventilated ?? this.ventilated,
      ventilationMode: ventilationMode ?? this.ventilationMode,
      fio2: fio2 ?? this.fio2,
      peep: peep ?? this.peep,
      onVasopressors: onVasopressors ?? this.onVasopressors,
      vasopressorDetails: vasopressorDetails ?? this.vasopressorDetails,
      onRenalSupport: onRenalSupport ?? this.onRenalSupport,
      renalSupportDetails: renalSupportDetails ?? this.renalSupportDetails,
      sedationScore: sedationScore ?? this.sedationScore,
      sepsisAlert: sepsisAlert ?? this.sepsisAlert,
      admittedAt: admittedAt ?? this.admittedAt,
      dischargedAt: dischargedAt ?? this.dischargedAt,
      dischargeDestination: dischargeDestination ?? this.dischargeDestination,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      wardName: wardName ?? this.wardName,
      bedNumber: bedNumber ?? this.bedNumber,
      admittedByName: admittedByName ?? this.admittedByName,
      admittedByEmployeeNo: admittedByEmployeeNo ?? this.admittedByEmployeeNo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (admissionId.present) {
      map['admission_id'] = Variable<String>(admissionId.value);
    }
    if (icuType.present) {
      map['icu_type'] = Variable<String>(icuType.value);
    }
    if (admissionReason.present) {
      map['admission_reason'] = Variable<String>(admissionReason.value);
    }
    if (apacheScore.present) {
      map['apache_score'] = Variable<int>(apacheScore.value);
    }
    if (sofaScore.present) {
      map['sofa_score'] = Variable<int>(sofaScore.value);
    }
    if (ventilated.present) {
      map['ventilated'] = Variable<bool>(ventilated.value);
    }
    if (ventilationMode.present) {
      map['ventilation_mode'] = Variable<String>(ventilationMode.value);
    }
    if (fio2.present) {
      map['fio2'] = Variable<double>(fio2.value);
    }
    if (peep.present) {
      map['peep'] = Variable<double>(peep.value);
    }
    if (onVasopressors.present) {
      map['on_vasopressors'] = Variable<bool>(onVasopressors.value);
    }
    if (vasopressorDetails.present) {
      map['vasopressor_details'] = Variable<String>(vasopressorDetails.value);
    }
    if (onRenalSupport.present) {
      map['on_renal_support'] = Variable<bool>(onRenalSupport.value);
    }
    if (renalSupportDetails.present) {
      map['renal_support_details'] = Variable<String>(
        renalSupportDetails.value,
      );
    }
    if (sedationScore.present) {
      map['sedation_score'] = Variable<String>(sedationScore.value);
    }
    if (sepsisAlert.present) {
      map['sepsis_alert'] = Variable<bool>(sepsisAlert.value);
    }
    if (admittedAt.present) {
      map['admitted_at'] = Variable<DateTime>(admittedAt.value);
    }
    if (dischargedAt.present) {
      map['discharged_at'] = Variable<DateTime>(dischargedAt.value);
    }
    if (dischargeDestination.present) {
      map['discharge_destination'] = Variable<String>(
        dischargeDestination.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (wardName.present) {
      map['ward_name'] = Variable<String>(wardName.value);
    }
    if (bedNumber.present) {
      map['bed_number'] = Variable<String>(bedNumber.value);
    }
    if (admittedByName.present) {
      map['admitted_by_name'] = Variable<String>(admittedByName.value);
    }
    if (admittedByEmployeeNo.present) {
      map['admitted_by_employee_no'] = Variable<String>(
        admittedByEmployeeNo.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalIcuAdmissionsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('admissionId: $admissionId, ')
          ..write('icuType: $icuType, ')
          ..write('admissionReason: $admissionReason, ')
          ..write('apacheScore: $apacheScore, ')
          ..write('sofaScore: $sofaScore, ')
          ..write('ventilated: $ventilated, ')
          ..write('ventilationMode: $ventilationMode, ')
          ..write('fio2: $fio2, ')
          ..write('peep: $peep, ')
          ..write('onVasopressors: $onVasopressors, ')
          ..write('vasopressorDetails: $vasopressorDetails, ')
          ..write('onRenalSupport: $onRenalSupport, ')
          ..write('renalSupportDetails: $renalSupportDetails, ')
          ..write('sedationScore: $sedationScore, ')
          ..write('sepsisAlert: $sepsisAlert, ')
          ..write('admittedAt: $admittedAt, ')
          ..write('dischargedAt: $dischargedAt, ')
          ..write('dischargeDestination: $dischargeDestination, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('wardName: $wardName, ')
          ..write('bedNumber: $bedNumber, ')
          ..write('admittedByName: $admittedByName, ')
          ..write('admittedByEmployeeNo: $admittedByEmployeeNo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalIcuObservationsTable extends LocalIcuObservations
    with TableInfo<$LocalIcuObservationsTable, LocalIcuObservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalIcuObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _icuAdmissionIdMeta = const VerificationMeta(
    'icuAdmissionId',
  );
  @override
  late final GeneratedColumn<String> icuAdmissionId = GeneratedColumn<String>(
    'icu_admission_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observedAtMeta = const VerificationMeta(
    'observedAt',
  );
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
    'observed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temperatureMeta = const VerificationMeta(
    'temperature',
  );
  @override
  late final GeneratedColumn<double> temperature = GeneratedColumn<double>(
    'temperature',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpSystolicMeta = const VerificationMeta(
    'bpSystolic',
  );
  @override
  late final GeneratedColumn<int> bpSystolic = GeneratedColumn<int>(
    'bp_systolic',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpDiastolicMeta = const VerificationMeta(
    'bpDiastolic',
  );
  @override
  late final GeneratedColumn<int> bpDiastolic = GeneratedColumn<int>(
    'bp_diastolic',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _meanArterialPressureMeta =
      const VerificationMeta('meanArterialPressure');
  @override
  late final GeneratedColumn<int> meanArterialPressure = GeneratedColumn<int>(
    'mean_arterial_pressure',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heartRateMeta = const VerificationMeta(
    'heartRate',
  );
  @override
  late final GeneratedColumn<int> heartRate = GeneratedColumn<int>(
    'heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _respiratoryRateMeta = const VerificationMeta(
    'respiratoryRate',
  );
  @override
  late final GeneratedColumn<int> respiratoryRate = GeneratedColumn<int>(
    'respiratory_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spo2Meta = const VerificationMeta('spo2');
  @override
  late final GeneratedColumn<double> spo2 = GeneratedColumn<double>(
    'spo2',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _etco2Meta = const VerificationMeta('etco2');
  @override
  late final GeneratedColumn<double> etco2 = GeneratedColumn<double>(
    'etco2',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gcsTotalMeta = const VerificationMeta(
    'gcsTotal',
  );
  @override
  late final GeneratedColumn<int> gcsTotal = GeneratedColumn<int>(
    'gcs_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rassScoreMeta = const VerificationMeta(
    'rassScore',
  );
  @override
  late final GeneratedColumn<int> rassScore = GeneratedColumn<int>(
    'rass_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pupilLeftMeta = const VerificationMeta(
    'pupilLeft',
  );
  @override
  late final GeneratedColumn<String> pupilLeft = GeneratedColumn<String>(
    'pupil_left',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pupilRightMeta = const VerificationMeta(
    'pupilRight',
  );
  @override
  late final GeneratedColumn<String> pupilRight = GeneratedColumn<String>(
    'pupil_right',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urineOutputMlHrMeta = const VerificationMeta(
    'urineOutputMlHr',
  );
  @override
  late final GeneratedColumn<double> urineOutputMlHr = GeneratedColumn<double>(
    'urine_output_ml_hr',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cvpMeta = const VerificationMeta('cvp');
  @override
  late final GeneratedColumn<int> cvp = GeneratedColumn<int>(
    'cvp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _icpMeta = const VerificationMeta('icp');
  @override
  late final GeneratedColumn<int> icp = GeneratedColumn<int>(
    'icp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    icuAdmissionId,
    patientId,
    observedAt,
    temperature,
    bpSystolic,
    bpDiastolic,
    meanArterialPressure,
    heartRate,
    respiratoryRate,
    spo2,
    etco2,
    gcsTotal,
    rassScore,
    pupilLeft,
    pupilRight,
    urineOutputMlHr,
    cvp,
    icp,
    notes,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_icu_observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalIcuObservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('icu_admission_id')) {
      context.handle(
        _icuAdmissionIdMeta,
        icuAdmissionId.isAcceptableOrUnknown(
          data['icu_admission_id']!,
          _icuAdmissionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_icuAdmissionIdMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    }
    if (data.containsKey('observed_at')) {
      context.handle(
        _observedAtMeta,
        observedAt.isAcceptableOrUnknown(data['observed_at']!, _observedAtMeta),
      );
    }
    if (data.containsKey('temperature')) {
      context.handle(
        _temperatureMeta,
        temperature.isAcceptableOrUnknown(
          data['temperature']!,
          _temperatureMeta,
        ),
      );
    }
    if (data.containsKey('bp_systolic')) {
      context.handle(
        _bpSystolicMeta,
        bpSystolic.isAcceptableOrUnknown(data['bp_systolic']!, _bpSystolicMeta),
      );
    }
    if (data.containsKey('bp_diastolic')) {
      context.handle(
        _bpDiastolicMeta,
        bpDiastolic.isAcceptableOrUnknown(
          data['bp_diastolic']!,
          _bpDiastolicMeta,
        ),
      );
    }
    if (data.containsKey('mean_arterial_pressure')) {
      context.handle(
        _meanArterialPressureMeta,
        meanArterialPressure.isAcceptableOrUnknown(
          data['mean_arterial_pressure']!,
          _meanArterialPressureMeta,
        ),
      );
    }
    if (data.containsKey('heart_rate')) {
      context.handle(
        _heartRateMeta,
        heartRate.isAcceptableOrUnknown(data['heart_rate']!, _heartRateMeta),
      );
    }
    if (data.containsKey('respiratory_rate')) {
      context.handle(
        _respiratoryRateMeta,
        respiratoryRate.isAcceptableOrUnknown(
          data['respiratory_rate']!,
          _respiratoryRateMeta,
        ),
      );
    }
    if (data.containsKey('spo2')) {
      context.handle(
        _spo2Meta,
        spo2.isAcceptableOrUnknown(data['spo2']!, _spo2Meta),
      );
    }
    if (data.containsKey('etco2')) {
      context.handle(
        _etco2Meta,
        etco2.isAcceptableOrUnknown(data['etco2']!, _etco2Meta),
      );
    }
    if (data.containsKey('gcs_total')) {
      context.handle(
        _gcsTotalMeta,
        gcsTotal.isAcceptableOrUnknown(data['gcs_total']!, _gcsTotalMeta),
      );
    }
    if (data.containsKey('rass_score')) {
      context.handle(
        _rassScoreMeta,
        rassScore.isAcceptableOrUnknown(data['rass_score']!, _rassScoreMeta),
      );
    }
    if (data.containsKey('pupil_left')) {
      context.handle(
        _pupilLeftMeta,
        pupilLeft.isAcceptableOrUnknown(data['pupil_left']!, _pupilLeftMeta),
      );
    }
    if (data.containsKey('pupil_right')) {
      context.handle(
        _pupilRightMeta,
        pupilRight.isAcceptableOrUnknown(data['pupil_right']!, _pupilRightMeta),
      );
    }
    if (data.containsKey('urine_output_ml_hr')) {
      context.handle(
        _urineOutputMlHrMeta,
        urineOutputMlHr.isAcceptableOrUnknown(
          data['urine_output_ml_hr']!,
          _urineOutputMlHrMeta,
        ),
      );
    }
    if (data.containsKey('cvp')) {
      context.handle(
        _cvpMeta,
        cvp.isAcceptableOrUnknown(data['cvp']!, _cvpMeta),
      );
    }
    if (data.containsKey('icp')) {
      context.handle(
        _icpMeta,
        icp.isAcceptableOrUnknown(data['icp']!, _icpMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalIcuObservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalIcuObservation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      icuAdmissionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icu_admission_id'],
      )!,
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      ),
      observedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}observed_at'],
      ),
      temperature: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature'],
      ),
      bpSystolic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bp_systolic'],
      ),
      bpDiastolic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bp_diastolic'],
      ),
      meanArterialPressure: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mean_arterial_pressure'],
      ),
      heartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heart_rate'],
      ),
      respiratoryRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}respiratory_rate'],
      ),
      spo2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}spo2'],
      ),
      etco2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}etco2'],
      ),
      gcsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gcs_total'],
      ),
      rassScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rass_score'],
      ),
      pupilLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pupil_left'],
      ),
      pupilRight: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pupil_right'],
      ),
      urineOutputMlHr: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}urine_output_ml_hr'],
      ),
      cvp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cvp'],
      ),
      icp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icp'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
    );
  }

  @override
  $LocalIcuObservationsTable createAlias(String alias) {
    return $LocalIcuObservationsTable(attachedDatabase, alias);
  }
}

class LocalIcuObservation extends DataClass
    implements Insertable<LocalIcuObservation> {
  final String id;
  final String? localOnlyId;
  final String icuAdmissionId;
  final String? patientId;
  final DateTime? observedAt;
  final double? temperature;
  final int? bpSystolic;
  final int? bpDiastolic;
  final int? meanArterialPressure;
  final int? heartRate;
  final int? respiratoryRate;
  final double? spo2;
  final double? etco2;
  final int? gcsTotal;
  final int? rassScore;
  final String? pupilLeft;
  final String? pupilRight;
  final double? urineOutputMlHr;
  final int? cvp;
  final int? icp;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  const LocalIcuObservation({
    required this.id,
    this.localOnlyId,
    required this.icuAdmissionId,
    this.patientId,
    this.observedAt,
    this.temperature,
    this.bpSystolic,
    this.bpDiastolic,
    this.meanArterialPressure,
    this.heartRate,
    this.respiratoryRate,
    this.spo2,
    this.etco2,
    this.gcsTotal,
    this.rassScore,
    this.pupilLeft,
    this.pupilRight,
    this.urineOutputMlHr,
    this.cvp,
    this.icp,
    this.notes,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    map['icu_admission_id'] = Variable<String>(icuAdmissionId);
    if (!nullToAbsent || patientId != null) {
      map['patient_id'] = Variable<String>(patientId);
    }
    if (!nullToAbsent || observedAt != null) {
      map['observed_at'] = Variable<DateTime>(observedAt);
    }
    if (!nullToAbsent || temperature != null) {
      map['temperature'] = Variable<double>(temperature);
    }
    if (!nullToAbsent || bpSystolic != null) {
      map['bp_systolic'] = Variable<int>(bpSystolic);
    }
    if (!nullToAbsent || bpDiastolic != null) {
      map['bp_diastolic'] = Variable<int>(bpDiastolic);
    }
    if (!nullToAbsent || meanArterialPressure != null) {
      map['mean_arterial_pressure'] = Variable<int>(meanArterialPressure);
    }
    if (!nullToAbsent || heartRate != null) {
      map['heart_rate'] = Variable<int>(heartRate);
    }
    if (!nullToAbsent || respiratoryRate != null) {
      map['respiratory_rate'] = Variable<int>(respiratoryRate);
    }
    if (!nullToAbsent || spo2 != null) {
      map['spo2'] = Variable<double>(spo2);
    }
    if (!nullToAbsent || etco2 != null) {
      map['etco2'] = Variable<double>(etco2);
    }
    if (!nullToAbsent || gcsTotal != null) {
      map['gcs_total'] = Variable<int>(gcsTotal);
    }
    if (!nullToAbsent || rassScore != null) {
      map['rass_score'] = Variable<int>(rassScore);
    }
    if (!nullToAbsent || pupilLeft != null) {
      map['pupil_left'] = Variable<String>(pupilLeft);
    }
    if (!nullToAbsent || pupilRight != null) {
      map['pupil_right'] = Variable<String>(pupilRight);
    }
    if (!nullToAbsent || urineOutputMlHr != null) {
      map['urine_output_ml_hr'] = Variable<double>(urineOutputMlHr);
    }
    if (!nullToAbsent || cvp != null) {
      map['cvp'] = Variable<int>(cvp);
    }
    if (!nullToAbsent || icp != null) {
      map['icp'] = Variable<int>(icp);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    return map;
  }

  LocalIcuObservationsCompanion toCompanion(bool nullToAbsent) {
    return LocalIcuObservationsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      icuAdmissionId: Value(icuAdmissionId),
      patientId: patientId == null && nullToAbsent
          ? const Value.absent()
          : Value(patientId),
      observedAt: observedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(observedAt),
      temperature: temperature == null && nullToAbsent
          ? const Value.absent()
          : Value(temperature),
      bpSystolic: bpSystolic == null && nullToAbsent
          ? const Value.absent()
          : Value(bpSystolic),
      bpDiastolic: bpDiastolic == null && nullToAbsent
          ? const Value.absent()
          : Value(bpDiastolic),
      meanArterialPressure: meanArterialPressure == null && nullToAbsent
          ? const Value.absent()
          : Value(meanArterialPressure),
      heartRate: heartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRate),
      respiratoryRate: respiratoryRate == null && nullToAbsent
          ? const Value.absent()
          : Value(respiratoryRate),
      spo2: spo2 == null && nullToAbsent ? const Value.absent() : Value(spo2),
      etco2: etco2 == null && nullToAbsent
          ? const Value.absent()
          : Value(etco2),
      gcsTotal: gcsTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(gcsTotal),
      rassScore: rassScore == null && nullToAbsent
          ? const Value.absent()
          : Value(rassScore),
      pupilLeft: pupilLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(pupilLeft),
      pupilRight: pupilRight == null && nullToAbsent
          ? const Value.absent()
          : Value(pupilRight),
      urineOutputMlHr: urineOutputMlHr == null && nullToAbsent
          ? const Value.absent()
          : Value(urineOutputMlHr),
      cvp: cvp == null && nullToAbsent ? const Value.absent() : Value(cvp),
      icp: icp == null && nullToAbsent ? const Value.absent() : Value(icp),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
    );
  }

  factory LocalIcuObservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalIcuObservation(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      icuAdmissionId: serializer.fromJson<String>(json['icuAdmissionId']),
      patientId: serializer.fromJson<String?>(json['patientId']),
      observedAt: serializer.fromJson<DateTime?>(json['observedAt']),
      temperature: serializer.fromJson<double?>(json['temperature']),
      bpSystolic: serializer.fromJson<int?>(json['bpSystolic']),
      bpDiastolic: serializer.fromJson<int?>(json['bpDiastolic']),
      meanArterialPressure: serializer.fromJson<int?>(
        json['meanArterialPressure'],
      ),
      heartRate: serializer.fromJson<int?>(json['heartRate']),
      respiratoryRate: serializer.fromJson<int?>(json['respiratoryRate']),
      spo2: serializer.fromJson<double?>(json['spo2']),
      etco2: serializer.fromJson<double?>(json['etco2']),
      gcsTotal: serializer.fromJson<int?>(json['gcsTotal']),
      rassScore: serializer.fromJson<int?>(json['rassScore']),
      pupilLeft: serializer.fromJson<String?>(json['pupilLeft']),
      pupilRight: serializer.fromJson<String?>(json['pupilRight']),
      urineOutputMlHr: serializer.fromJson<double?>(json['urineOutputMlHr']),
      cvp: serializer.fromJson<int?>(json['cvp']),
      icp: serializer.fromJson<int?>(json['icp']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'icuAdmissionId': serializer.toJson<String>(icuAdmissionId),
      'patientId': serializer.toJson<String?>(patientId),
      'observedAt': serializer.toJson<DateTime?>(observedAt),
      'temperature': serializer.toJson<double?>(temperature),
      'bpSystolic': serializer.toJson<int?>(bpSystolic),
      'bpDiastolic': serializer.toJson<int?>(bpDiastolic),
      'meanArterialPressure': serializer.toJson<int?>(meanArterialPressure),
      'heartRate': serializer.toJson<int?>(heartRate),
      'respiratoryRate': serializer.toJson<int?>(respiratoryRate),
      'spo2': serializer.toJson<double?>(spo2),
      'etco2': serializer.toJson<double?>(etco2),
      'gcsTotal': serializer.toJson<int?>(gcsTotal),
      'rassScore': serializer.toJson<int?>(rassScore),
      'pupilLeft': serializer.toJson<String?>(pupilLeft),
      'pupilRight': serializer.toJson<String?>(pupilRight),
      'urineOutputMlHr': serializer.toJson<double?>(urineOutputMlHr),
      'cvp': serializer.toJson<int?>(cvp),
      'icp': serializer.toJson<int?>(icp),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
    };
  }

  LocalIcuObservation copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    String? icuAdmissionId,
    Value<String?> patientId = const Value.absent(),
    Value<DateTime?> observedAt = const Value.absent(),
    Value<double?> temperature = const Value.absent(),
    Value<int?> bpSystolic = const Value.absent(),
    Value<int?> bpDiastolic = const Value.absent(),
    Value<int?> meanArterialPressure = const Value.absent(),
    Value<int?> heartRate = const Value.absent(),
    Value<int?> respiratoryRate = const Value.absent(),
    Value<double?> spo2 = const Value.absent(),
    Value<double?> etco2 = const Value.absent(),
    Value<int?> gcsTotal = const Value.absent(),
    Value<int?> rassScore = const Value.absent(),
    Value<String?> pupilLeft = const Value.absent(),
    Value<String?> pupilRight = const Value.absent(),
    Value<double?> urineOutputMlHr = const Value.absent(),
    Value<int?> cvp = const Value.absent(),
    Value<int?> icp = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
  }) => LocalIcuObservation(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    icuAdmissionId: icuAdmissionId ?? this.icuAdmissionId,
    patientId: patientId.present ? patientId.value : this.patientId,
    observedAt: observedAt.present ? observedAt.value : this.observedAt,
    temperature: temperature.present ? temperature.value : this.temperature,
    bpSystolic: bpSystolic.present ? bpSystolic.value : this.bpSystolic,
    bpDiastolic: bpDiastolic.present ? bpDiastolic.value : this.bpDiastolic,
    meanArterialPressure: meanArterialPressure.present
        ? meanArterialPressure.value
        : this.meanArterialPressure,
    heartRate: heartRate.present ? heartRate.value : this.heartRate,
    respiratoryRate: respiratoryRate.present
        ? respiratoryRate.value
        : this.respiratoryRate,
    spo2: spo2.present ? spo2.value : this.spo2,
    etco2: etco2.present ? etco2.value : this.etco2,
    gcsTotal: gcsTotal.present ? gcsTotal.value : this.gcsTotal,
    rassScore: rassScore.present ? rassScore.value : this.rassScore,
    pupilLeft: pupilLeft.present ? pupilLeft.value : this.pupilLeft,
    pupilRight: pupilRight.present ? pupilRight.value : this.pupilRight,
    urineOutputMlHr: urineOutputMlHr.present
        ? urineOutputMlHr.value
        : this.urineOutputMlHr,
    cvp: cvp.present ? cvp.value : this.cvp,
    icp: icp.present ? icp.value : this.icp,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
  );
  LocalIcuObservation copyWithCompanion(LocalIcuObservationsCompanion data) {
    return LocalIcuObservation(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      icuAdmissionId: data.icuAdmissionId.present
          ? data.icuAdmissionId.value
          : this.icuAdmissionId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      observedAt: data.observedAt.present
          ? data.observedAt.value
          : this.observedAt,
      temperature: data.temperature.present
          ? data.temperature.value
          : this.temperature,
      bpSystolic: data.bpSystolic.present
          ? data.bpSystolic.value
          : this.bpSystolic,
      bpDiastolic: data.bpDiastolic.present
          ? data.bpDiastolic.value
          : this.bpDiastolic,
      meanArterialPressure: data.meanArterialPressure.present
          ? data.meanArterialPressure.value
          : this.meanArterialPressure,
      heartRate: data.heartRate.present ? data.heartRate.value : this.heartRate,
      respiratoryRate: data.respiratoryRate.present
          ? data.respiratoryRate.value
          : this.respiratoryRate,
      spo2: data.spo2.present ? data.spo2.value : this.spo2,
      etco2: data.etco2.present ? data.etco2.value : this.etco2,
      gcsTotal: data.gcsTotal.present ? data.gcsTotal.value : this.gcsTotal,
      rassScore: data.rassScore.present ? data.rassScore.value : this.rassScore,
      pupilLeft: data.pupilLeft.present ? data.pupilLeft.value : this.pupilLeft,
      pupilRight: data.pupilRight.present
          ? data.pupilRight.value
          : this.pupilRight,
      urineOutputMlHr: data.urineOutputMlHr.present
          ? data.urineOutputMlHr.value
          : this.urineOutputMlHr,
      cvp: data.cvp.present ? data.cvp.value : this.cvp,
      icp: data.icp.present ? data.icp.value : this.icp,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalIcuObservation(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('icuAdmissionId: $icuAdmissionId, ')
          ..write('patientId: $patientId, ')
          ..write('observedAt: $observedAt, ')
          ..write('temperature: $temperature, ')
          ..write('bpSystolic: $bpSystolic, ')
          ..write('bpDiastolic: $bpDiastolic, ')
          ..write('meanArterialPressure: $meanArterialPressure, ')
          ..write('heartRate: $heartRate, ')
          ..write('respiratoryRate: $respiratoryRate, ')
          ..write('spo2: $spo2, ')
          ..write('etco2: $etco2, ')
          ..write('gcsTotal: $gcsTotal, ')
          ..write('rassScore: $rassScore, ')
          ..write('pupilLeft: $pupilLeft, ')
          ..write('pupilRight: $pupilRight, ')
          ..write('urineOutputMlHr: $urineOutputMlHr, ')
          ..write('cvp: $cvp, ')
          ..write('icp: $icp, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    icuAdmissionId,
    patientId,
    observedAt,
    temperature,
    bpSystolic,
    bpDiastolic,
    meanArterialPressure,
    heartRate,
    respiratoryRate,
    spo2,
    etco2,
    gcsTotal,
    rassScore,
    pupilLeft,
    pupilRight,
    urineOutputMlHr,
    cvp,
    icp,
    notes,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalIcuObservation &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.icuAdmissionId == this.icuAdmissionId &&
          other.patientId == this.patientId &&
          other.observedAt == this.observedAt &&
          other.temperature == this.temperature &&
          other.bpSystolic == this.bpSystolic &&
          other.bpDiastolic == this.bpDiastolic &&
          other.meanArterialPressure == this.meanArterialPressure &&
          other.heartRate == this.heartRate &&
          other.respiratoryRate == this.respiratoryRate &&
          other.spo2 == this.spo2 &&
          other.etco2 == this.etco2 &&
          other.gcsTotal == this.gcsTotal &&
          other.rassScore == this.rassScore &&
          other.pupilLeft == this.pupilLeft &&
          other.pupilRight == this.pupilRight &&
          other.urineOutputMlHr == this.urineOutputMlHr &&
          other.cvp == this.cvp &&
          other.icp == this.icp &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges);
}

class LocalIcuObservationsCompanion
    extends UpdateCompanion<LocalIcuObservation> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String> icuAdmissionId;
  final Value<String?> patientId;
  final Value<DateTime?> observedAt;
  final Value<double?> temperature;
  final Value<int?> bpSystolic;
  final Value<int?> bpDiastolic;
  final Value<int?> meanArterialPressure;
  final Value<int?> heartRate;
  final Value<int?> respiratoryRate;
  final Value<double?> spo2;
  final Value<double?> etco2;
  final Value<int?> gcsTotal;
  final Value<int?> rassScore;
  final Value<String?> pupilLeft;
  final Value<String?> pupilRight;
  final Value<double?> urineOutputMlHr;
  final Value<int?> cvp;
  final Value<int?> icp;
  final Value<String?> notes;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<int> rowid;
  const LocalIcuObservationsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.icuAdmissionId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.temperature = const Value.absent(),
    this.bpSystolic = const Value.absent(),
    this.bpDiastolic = const Value.absent(),
    this.meanArterialPressure = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.respiratoryRate = const Value.absent(),
    this.spo2 = const Value.absent(),
    this.etco2 = const Value.absent(),
    this.gcsTotal = const Value.absent(),
    this.rassScore = const Value.absent(),
    this.pupilLeft = const Value.absent(),
    this.pupilRight = const Value.absent(),
    this.urineOutputMlHr = const Value.absent(),
    this.cvp = const Value.absent(),
    this.icp = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalIcuObservationsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    required String icuAdmissionId,
    this.patientId = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.temperature = const Value.absent(),
    this.bpSystolic = const Value.absent(),
    this.bpDiastolic = const Value.absent(),
    this.meanArterialPressure = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.respiratoryRate = const Value.absent(),
    this.spo2 = const Value.absent(),
    this.etco2 = const Value.absent(),
    this.gcsTotal = const Value.absent(),
    this.rassScore = const Value.absent(),
    this.pupilLeft = const Value.absent(),
    this.pupilRight = const Value.absent(),
    this.urineOutputMlHr = const Value.absent(),
    this.cvp = const Value.absent(),
    this.icp = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       icuAdmissionId = Value(icuAdmissionId);
  static Insertable<LocalIcuObservation> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? icuAdmissionId,
    Expression<String>? patientId,
    Expression<DateTime>? observedAt,
    Expression<double>? temperature,
    Expression<int>? bpSystolic,
    Expression<int>? bpDiastolic,
    Expression<int>? meanArterialPressure,
    Expression<int>? heartRate,
    Expression<int>? respiratoryRate,
    Expression<double>? spo2,
    Expression<double>? etco2,
    Expression<int>? gcsTotal,
    Expression<int>? rassScore,
    Expression<String>? pupilLeft,
    Expression<String>? pupilRight,
    Expression<double>? urineOutputMlHr,
    Expression<int>? cvp,
    Expression<int>? icp,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (icuAdmissionId != null) 'icu_admission_id': icuAdmissionId,
      if (patientId != null) 'patient_id': patientId,
      if (observedAt != null) 'observed_at': observedAt,
      if (temperature != null) 'temperature': temperature,
      if (bpSystolic != null) 'bp_systolic': bpSystolic,
      if (bpDiastolic != null) 'bp_diastolic': bpDiastolic,
      if (meanArterialPressure != null)
        'mean_arterial_pressure': meanArterialPressure,
      if (heartRate != null) 'heart_rate': heartRate,
      if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
      if (spo2 != null) 'spo2': spo2,
      if (etco2 != null) 'etco2': etco2,
      if (gcsTotal != null) 'gcs_total': gcsTotal,
      if (rassScore != null) 'rass_score': rassScore,
      if (pupilLeft != null) 'pupil_left': pupilLeft,
      if (pupilRight != null) 'pupil_right': pupilRight,
      if (urineOutputMlHr != null) 'urine_output_ml_hr': urineOutputMlHr,
      if (cvp != null) 'cvp': cvp,
      if (icp != null) 'icp': icp,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalIcuObservationsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String>? icuAdmissionId,
    Value<String?>? patientId,
    Value<DateTime?>? observedAt,
    Value<double?>? temperature,
    Value<int?>? bpSystolic,
    Value<int?>? bpDiastolic,
    Value<int?>? meanArterialPressure,
    Value<int?>? heartRate,
    Value<int?>? respiratoryRate,
    Value<double?>? spo2,
    Value<double?>? etco2,
    Value<int?>? gcsTotal,
    Value<int?>? rassScore,
    Value<String?>? pupilLeft,
    Value<String?>? pupilRight,
    Value<double?>? urineOutputMlHr,
    Value<int?>? cvp,
    Value<int?>? icp,
    Value<String?>? notes,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<int>? rowid,
  }) {
    return LocalIcuObservationsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      icuAdmissionId: icuAdmissionId ?? this.icuAdmissionId,
      patientId: patientId ?? this.patientId,
      observedAt: observedAt ?? this.observedAt,
      temperature: temperature ?? this.temperature,
      bpSystolic: bpSystolic ?? this.bpSystolic,
      bpDiastolic: bpDiastolic ?? this.bpDiastolic,
      meanArterialPressure: meanArterialPressure ?? this.meanArterialPressure,
      heartRate: heartRate ?? this.heartRate,
      respiratoryRate: respiratoryRate ?? this.respiratoryRate,
      spo2: spo2 ?? this.spo2,
      etco2: etco2 ?? this.etco2,
      gcsTotal: gcsTotal ?? this.gcsTotal,
      rassScore: rassScore ?? this.rassScore,
      pupilLeft: pupilLeft ?? this.pupilLeft,
      pupilRight: pupilRight ?? this.pupilRight,
      urineOutputMlHr: urineOutputMlHr ?? this.urineOutputMlHr,
      cvp: cvp ?? this.cvp,
      icp: icp ?? this.icp,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (icuAdmissionId.present) {
      map['icu_admission_id'] = Variable<String>(icuAdmissionId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    if (temperature.present) {
      map['temperature'] = Variable<double>(temperature.value);
    }
    if (bpSystolic.present) {
      map['bp_systolic'] = Variable<int>(bpSystolic.value);
    }
    if (bpDiastolic.present) {
      map['bp_diastolic'] = Variable<int>(bpDiastolic.value);
    }
    if (meanArterialPressure.present) {
      map['mean_arterial_pressure'] = Variable<int>(meanArterialPressure.value);
    }
    if (heartRate.present) {
      map['heart_rate'] = Variable<int>(heartRate.value);
    }
    if (respiratoryRate.present) {
      map['respiratory_rate'] = Variable<int>(respiratoryRate.value);
    }
    if (spo2.present) {
      map['spo2'] = Variable<double>(spo2.value);
    }
    if (etco2.present) {
      map['etco2'] = Variable<double>(etco2.value);
    }
    if (gcsTotal.present) {
      map['gcs_total'] = Variable<int>(gcsTotal.value);
    }
    if (rassScore.present) {
      map['rass_score'] = Variable<int>(rassScore.value);
    }
    if (pupilLeft.present) {
      map['pupil_left'] = Variable<String>(pupilLeft.value);
    }
    if (pupilRight.present) {
      map['pupil_right'] = Variable<String>(pupilRight.value);
    }
    if (urineOutputMlHr.present) {
      map['urine_output_ml_hr'] = Variable<double>(urineOutputMlHr.value);
    }
    if (cvp.present) {
      map['cvp'] = Variable<int>(cvp.value);
    }
    if (icp.present) {
      map['icp'] = Variable<int>(icp.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalIcuObservationsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('icuAdmissionId: $icuAdmissionId, ')
          ..write('patientId: $patientId, ')
          ..write('observedAt: $observedAt, ')
          ..write('temperature: $temperature, ')
          ..write('bpSystolic: $bpSystolic, ')
          ..write('bpDiastolic: $bpDiastolic, ')
          ..write('meanArterialPressure: $meanArterialPressure, ')
          ..write('heartRate: $heartRate, ')
          ..write('respiratoryRate: $respiratoryRate, ')
          ..write('spo2: $spo2, ')
          ..write('etco2: $etco2, ')
          ..write('gcsTotal: $gcsTotal, ')
          ..write('rassScore: $rassScore, ')
          ..write('pupilLeft: $pupilLeft, ')
          ..write('pupilRight: $pupilRight, ')
          ..write('urineOutputMlHr: $urineOutputMlHr, ')
          ..write('cvp: $cvp, ')
          ..write('icp: $icp, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalInfusionsTable extends LocalInfusions
    with TableInfo<$LocalInfusionsTable, LocalInfusion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalInfusionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _admissionIdMeta = const VerificationMeta(
    'admissionId',
  );
  @override
  late final GeneratedColumn<String> admissionId = GeneratedColumn<String>(
    'admission_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drugNameMeta = const VerificationMeta(
    'drugName',
  );
  @override
  late final GeneratedColumn<String> drugName = GeneratedColumn<String>(
    'drug_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _concentrationMeta = const VerificationMeta(
    'concentration',
  );
  @override
  late final GeneratedColumn<String> concentration = GeneratedColumn<String>(
    'concentration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateMlHrMeta = const VerificationMeta(
    'rateMlHr',
  );
  @override
  late final GeneratedColumn<double> rateMlHr = GeneratedColumn<double>(
    'rate_ml_hr',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalVolumeMlMeta = const VerificationMeta(
    'totalVolumeMl',
  );
  @override
  late final GeneratedColumn<double> totalVolumeMl = GeneratedColumn<double>(
    'total_volume_ml',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routeMeta = const VerificationMeta('route');
  @override
  late final GeneratedColumn<String> route = GeneratedColumn<String>(
    'route',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('IV'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stoppedAtMeta = const VerificationMeta(
    'stoppedAt',
  );
  @override
  late final GeneratedColumn<DateTime> stoppedAt = GeneratedColumn<DateTime>(
    'stopped_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    admissionId,
    drugName,
    concentration,
    rateMlHr,
    totalVolumeMl,
    route,
    startedAt,
    stoppedAt,
    reason,
    notes,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_infusions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalInfusion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    }
    if (data.containsKey('admission_id')) {
      context.handle(
        _admissionIdMeta,
        admissionId.isAcceptableOrUnknown(
          data['admission_id']!,
          _admissionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_admissionIdMeta);
    }
    if (data.containsKey('drug_name')) {
      context.handle(
        _drugNameMeta,
        drugName.isAcceptableOrUnknown(data['drug_name']!, _drugNameMeta),
      );
    } else if (isInserting) {
      context.missing(_drugNameMeta);
    }
    if (data.containsKey('concentration')) {
      context.handle(
        _concentrationMeta,
        concentration.isAcceptableOrUnknown(
          data['concentration']!,
          _concentrationMeta,
        ),
      );
    }
    if (data.containsKey('rate_ml_hr')) {
      context.handle(
        _rateMlHrMeta,
        rateMlHr.isAcceptableOrUnknown(data['rate_ml_hr']!, _rateMlHrMeta),
      );
    }
    if (data.containsKey('total_volume_ml')) {
      context.handle(
        _totalVolumeMlMeta,
        totalVolumeMl.isAcceptableOrUnknown(
          data['total_volume_ml']!,
          _totalVolumeMlMeta,
        ),
      );
    }
    if (data.containsKey('route')) {
      context.handle(
        _routeMeta,
        route.isAcceptableOrUnknown(data['route']!, _routeMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('stopped_at')) {
      context.handle(
        _stoppedAtMeta,
        stoppedAt.isAcceptableOrUnknown(data['stopped_at']!, _stoppedAtMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalInfusion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalInfusion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      ),
      admissionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admission_id'],
      )!,
      drugName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drug_name'],
      )!,
      concentration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concentration'],
      ),
      rateMlHr: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate_ml_hr'],
      ),
      totalVolumeMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_volume_ml'],
      ),
      route: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      stoppedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}stopped_at'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
    );
  }

  @override
  $LocalInfusionsTable createAlias(String alias) {
    return $LocalInfusionsTable(attachedDatabase, alias);
  }
}

class LocalInfusion extends DataClass implements Insertable<LocalInfusion> {
  final String id;
  final String? localOnlyId;
  final String? patientId;
  final String admissionId;
  final String drugName;
  final String? concentration;
  final double? rateMlHr;
  final double? totalVolumeMl;
  final String route;
  final DateTime? startedAt;
  final DateTime? stoppedAt;
  final String? reason;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  const LocalInfusion({
    required this.id,
    this.localOnlyId,
    this.patientId,
    required this.admissionId,
    required this.drugName,
    this.concentration,
    this.rateMlHr,
    this.totalVolumeMl,
    required this.route,
    this.startedAt,
    this.stoppedAt,
    this.reason,
    this.notes,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    if (!nullToAbsent || patientId != null) {
      map['patient_id'] = Variable<String>(patientId);
    }
    map['admission_id'] = Variable<String>(admissionId);
    map['drug_name'] = Variable<String>(drugName);
    if (!nullToAbsent || concentration != null) {
      map['concentration'] = Variable<String>(concentration);
    }
    if (!nullToAbsent || rateMlHr != null) {
      map['rate_ml_hr'] = Variable<double>(rateMlHr);
    }
    if (!nullToAbsent || totalVolumeMl != null) {
      map['total_volume_ml'] = Variable<double>(totalVolumeMl);
    }
    map['route'] = Variable<String>(route);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || stoppedAt != null) {
      map['stopped_at'] = Variable<DateTime>(stoppedAt);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    return map;
  }

  LocalInfusionsCompanion toCompanion(bool nullToAbsent) {
    return LocalInfusionsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: patientId == null && nullToAbsent
          ? const Value.absent()
          : Value(patientId),
      admissionId: Value(admissionId),
      drugName: Value(drugName),
      concentration: concentration == null && nullToAbsent
          ? const Value.absent()
          : Value(concentration),
      rateMlHr: rateMlHr == null && nullToAbsent
          ? const Value.absent()
          : Value(rateMlHr),
      totalVolumeMl: totalVolumeMl == null && nullToAbsent
          ? const Value.absent()
          : Value(totalVolumeMl),
      route: Value(route),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      stoppedAt: stoppedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(stoppedAt),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
    );
  }

  factory LocalInfusion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalInfusion(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String?>(json['patientId']),
      admissionId: serializer.fromJson<String>(json['admissionId']),
      drugName: serializer.fromJson<String>(json['drugName']),
      concentration: serializer.fromJson<String?>(json['concentration']),
      rateMlHr: serializer.fromJson<double?>(json['rateMlHr']),
      totalVolumeMl: serializer.fromJson<double?>(json['totalVolumeMl']),
      route: serializer.fromJson<String>(json['route']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      stoppedAt: serializer.fromJson<DateTime?>(json['stoppedAt']),
      reason: serializer.fromJson<String?>(json['reason']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String?>(patientId),
      'admissionId': serializer.toJson<String>(admissionId),
      'drugName': serializer.toJson<String>(drugName),
      'concentration': serializer.toJson<String?>(concentration),
      'rateMlHr': serializer.toJson<double?>(rateMlHr),
      'totalVolumeMl': serializer.toJson<double?>(totalVolumeMl),
      'route': serializer.toJson<String>(route),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'stoppedAt': serializer.toJson<DateTime?>(stoppedAt),
      'reason': serializer.toJson<String?>(reason),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
    };
  }

  LocalInfusion copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    Value<String?> patientId = const Value.absent(),
    String? admissionId,
    String? drugName,
    Value<String?> concentration = const Value.absent(),
    Value<double?> rateMlHr = const Value.absent(),
    Value<double?> totalVolumeMl = const Value.absent(),
    String? route,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> stoppedAt = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
  }) => LocalInfusion(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId.present ? patientId.value : this.patientId,
    admissionId: admissionId ?? this.admissionId,
    drugName: drugName ?? this.drugName,
    concentration: concentration.present
        ? concentration.value
        : this.concentration,
    rateMlHr: rateMlHr.present ? rateMlHr.value : this.rateMlHr,
    totalVolumeMl: totalVolumeMl.present
        ? totalVolumeMl.value
        : this.totalVolumeMl,
    route: route ?? this.route,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    stoppedAt: stoppedAt.present ? stoppedAt.value : this.stoppedAt,
    reason: reason.present ? reason.value : this.reason,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
  );
  LocalInfusion copyWithCompanion(LocalInfusionsCompanion data) {
    return LocalInfusion(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      admissionId: data.admissionId.present
          ? data.admissionId.value
          : this.admissionId,
      drugName: data.drugName.present ? data.drugName.value : this.drugName,
      concentration: data.concentration.present
          ? data.concentration.value
          : this.concentration,
      rateMlHr: data.rateMlHr.present ? data.rateMlHr.value : this.rateMlHr,
      totalVolumeMl: data.totalVolumeMl.present
          ? data.totalVolumeMl.value
          : this.totalVolumeMl,
      route: data.route.present ? data.route.value : this.route,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      stoppedAt: data.stoppedAt.present ? data.stoppedAt.value : this.stoppedAt,
      reason: data.reason.present ? data.reason.value : this.reason,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalInfusion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('admissionId: $admissionId, ')
          ..write('drugName: $drugName, ')
          ..write('concentration: $concentration, ')
          ..write('rateMlHr: $rateMlHr, ')
          ..write('totalVolumeMl: $totalVolumeMl, ')
          ..write('route: $route, ')
          ..write('startedAt: $startedAt, ')
          ..write('stoppedAt: $stoppedAt, ')
          ..write('reason: $reason, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    localOnlyId,
    patientId,
    admissionId,
    drugName,
    concentration,
    rateMlHr,
    totalVolumeMl,
    route,
    startedAt,
    stoppedAt,
    reason,
    notes,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalInfusion &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.admissionId == this.admissionId &&
          other.drugName == this.drugName &&
          other.concentration == this.concentration &&
          other.rateMlHr == this.rateMlHr &&
          other.totalVolumeMl == this.totalVolumeMl &&
          other.route == this.route &&
          other.startedAt == this.startedAt &&
          other.stoppedAt == this.stoppedAt &&
          other.reason == this.reason &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges);
}

class LocalInfusionsCompanion extends UpdateCompanion<LocalInfusion> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String?> patientId;
  final Value<String> admissionId;
  final Value<String> drugName;
  final Value<String?> concentration;
  final Value<double?> rateMlHr;
  final Value<double?> totalVolumeMl;
  final Value<String> route;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> stoppedAt;
  final Value<String?> reason;
  final Value<String?> notes;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<int> rowid;
  const LocalInfusionsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.admissionId = const Value.absent(),
    this.drugName = const Value.absent(),
    this.concentration = const Value.absent(),
    this.rateMlHr = const Value.absent(),
    this.totalVolumeMl = const Value.absent(),
    this.route = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.stoppedAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalInfusionsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    required String admissionId,
    required String drugName,
    this.concentration = const Value.absent(),
    this.rateMlHr = const Value.absent(),
    this.totalVolumeMl = const Value.absent(),
    this.route = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.stoppedAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       admissionId = Value(admissionId),
       drugName = Value(drugName);
  static Insertable<LocalInfusion> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<String>? admissionId,
    Expression<String>? drugName,
    Expression<String>? concentration,
    Expression<double>? rateMlHr,
    Expression<double>? totalVolumeMl,
    Expression<String>? route,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? stoppedAt,
    Expression<String>? reason,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (admissionId != null) 'admission_id': admissionId,
      if (drugName != null) 'drug_name': drugName,
      if (concentration != null) 'concentration': concentration,
      if (rateMlHr != null) 'rate_ml_hr': rateMlHr,
      if (totalVolumeMl != null) 'total_volume_ml': totalVolumeMl,
      if (route != null) 'route': route,
      if (startedAt != null) 'started_at': startedAt,
      if (stoppedAt != null) 'stopped_at': stoppedAt,
      if (reason != null) 'reason': reason,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalInfusionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String?>? patientId,
    Value<String>? admissionId,
    Value<String>? drugName,
    Value<String?>? concentration,
    Value<double?>? rateMlHr,
    Value<double?>? totalVolumeMl,
    Value<String>? route,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? stoppedAt,
    Value<String?>? reason,
    Value<String?>? notes,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<int>? rowid,
  }) {
    return LocalInfusionsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      admissionId: admissionId ?? this.admissionId,
      drugName: drugName ?? this.drugName,
      concentration: concentration ?? this.concentration,
      rateMlHr: rateMlHr ?? this.rateMlHr,
      totalVolumeMl: totalVolumeMl ?? this.totalVolumeMl,
      route: route ?? this.route,
      startedAt: startedAt ?? this.startedAt,
      stoppedAt: stoppedAt ?? this.stoppedAt,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (admissionId.present) {
      map['admission_id'] = Variable<String>(admissionId.value);
    }
    if (drugName.present) {
      map['drug_name'] = Variable<String>(drugName.value);
    }
    if (concentration.present) {
      map['concentration'] = Variable<String>(concentration.value);
    }
    if (rateMlHr.present) {
      map['rate_ml_hr'] = Variable<double>(rateMlHr.value);
    }
    if (totalVolumeMl.present) {
      map['total_volume_ml'] = Variable<double>(totalVolumeMl.value);
    }
    if (route.present) {
      map['route'] = Variable<String>(route.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (stoppedAt.present) {
      map['stopped_at'] = Variable<DateTime>(stoppedAt.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalInfusionsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('admissionId: $admissionId, ')
          ..write('drugName: $drugName, ')
          ..write('concentration: $concentration, ')
          ..write('rateMlHr: $rateMlHr, ')
          ..write('totalVolumeMl: $totalVolumeMl, ')
          ..write('route: $route, ')
          ..write('startedAt: $startedAt, ')
          ..write('stoppedAt: $stoppedAt, ')
          ..write('reason: $reason, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalEncountersTable extends LocalEncounters
    with TableInfo<$LocalEncountersTable, LocalEncounter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalEncountersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encounterTypeMeta = const VerificationMeta(
    'encounterType',
  );
  @override
  late final GeneratedColumn<String> encounterType = GeneratedColumn<String>(
    'encounter_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('outpatient'),
  );
  static const VerificationMeta _departmentIdMeta = const VerificationMeta(
    'departmentId',
  );
  @override
  late final GeneratedColumn<String> departmentId = GeneratedColumn<String>(
    'department_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _primaryClinicianIdMeta =
      const VerificationMeta('primaryClinicianId');
  @override
  late final GeneratedColumn<String> primaryClinicianId =
      GeneratedColumn<String>(
        'primary_clinician_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _chiefComplaintMeta = const VerificationMeta(
    'chiefComplaint',
  );
  @override
  late final GeneratedColumn<String> chiefComplaint = GeneratedColumn<String>(
    'chief_complaint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referralReasonMeta = const VerificationMeta(
    'referralReason',
  );
  @override
  late final GeneratedColumn<String> referralReason = GeneratedColumn<String>(
    'referral_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referredToDeptMeta = const VerificationMeta(
    'referredToDept',
  );
  @override
  late final GeneratedColumn<String> referredToDept = GeneratedColumn<String>(
    'referred_to_dept',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referredFromFacilityMeta =
      const VerificationMeta('referredFromFacility');
  @override
  late final GeneratedColumn<String> referredFromFacility =
      GeneratedColumn<String>(
        'referred_from_facility',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _departmentNameMeta = const VerificationMeta(
    'departmentName',
  );
  @override
  late final GeneratedColumn<String> departmentName = GeneratedColumn<String>(
    'department_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clinicianFullNameMeta = const VerificationMeta(
    'clinicianFullName',
  );
  @override
  late final GeneratedColumn<String> clinicianFullName =
      GeneratedColumn<String>(
        'clinician_full_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    encounterType,
    departmentId,
    primaryClinicianId,
    chiefComplaint,
    referralReason,
    referredToDept,
    referredFromFacility,
    status,
    outcome,
    endTime,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    departmentName,
    clinicianFullName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_encounters';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalEncounter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('encounter_type')) {
      context.handle(
        _encounterTypeMeta,
        encounterType.isAcceptableOrUnknown(
          data['encounter_type']!,
          _encounterTypeMeta,
        ),
      );
    }
    if (data.containsKey('department_id')) {
      context.handle(
        _departmentIdMeta,
        departmentId.isAcceptableOrUnknown(
          data['department_id']!,
          _departmentIdMeta,
        ),
      );
    }
    if (data.containsKey('primary_clinician_id')) {
      context.handle(
        _primaryClinicianIdMeta,
        primaryClinicianId.isAcceptableOrUnknown(
          data['primary_clinician_id']!,
          _primaryClinicianIdMeta,
        ),
      );
    }
    if (data.containsKey('chief_complaint')) {
      context.handle(
        _chiefComplaintMeta,
        chiefComplaint.isAcceptableOrUnknown(
          data['chief_complaint']!,
          _chiefComplaintMeta,
        ),
      );
    }
    if (data.containsKey('referral_reason')) {
      context.handle(
        _referralReasonMeta,
        referralReason.isAcceptableOrUnknown(
          data['referral_reason']!,
          _referralReasonMeta,
        ),
      );
    }
    if (data.containsKey('referred_to_dept')) {
      context.handle(
        _referredToDeptMeta,
        referredToDept.isAcceptableOrUnknown(
          data['referred_to_dept']!,
          _referredToDeptMeta,
        ),
      );
    }
    if (data.containsKey('referred_from_facility')) {
      context.handle(
        _referredFromFacilityMeta,
        referredFromFacility.isAcceptableOrUnknown(
          data['referred_from_facility']!,
          _referredFromFacilityMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('department_name')) {
      context.handle(
        _departmentNameMeta,
        departmentName.isAcceptableOrUnknown(
          data['department_name']!,
          _departmentNameMeta,
        ),
      );
    }
    if (data.containsKey('clinician_full_name')) {
      context.handle(
        _clinicianFullNameMeta,
        clinicianFullName.isAcceptableOrUnknown(
          data['clinician_full_name']!,
          _clinicianFullNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalEncounter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalEncounter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      encounterType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encounter_type'],
      )!,
      departmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department_id'],
      ),
      primaryClinicianId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_clinician_id'],
      ),
      chiefComplaint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chief_complaint'],
      ),
      referralReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referral_reason'],
      ),
      referredToDept: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referred_to_dept'],
      ),
      referredFromFacility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referred_from_facility'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      departmentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department_name'],
      ),
      clinicianFullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinician_full_name'],
      ),
    );
  }

  @override
  $LocalEncountersTable createAlias(String alias) {
    return $LocalEncountersTable(attachedDatabase, alias);
  }
}

class LocalEncounter extends DataClass implements Insertable<LocalEncounter> {
  final String id;
  final String? localOnlyId;
  final String patientId;
  final String encounterType;
  final String? departmentId;
  final String? primaryClinicianId;
  final String? chiefComplaint;
  final String? referralReason;
  final String? referredToDept;
  final String? referredFromFacility;
  final String status;
  final String? outcome;
  final DateTime? endTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? departmentName;
  final String? clinicianFullName;
  const LocalEncounter({
    required this.id,
    this.localOnlyId,
    required this.patientId,
    required this.encounterType,
    this.departmentId,
    this.primaryClinicianId,
    this.chiefComplaint,
    this.referralReason,
    this.referredToDept,
    this.referredFromFacility,
    required this.status,
    this.outcome,
    this.endTime,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.departmentName,
    this.clinicianFullName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    map['patient_id'] = Variable<String>(patientId);
    map['encounter_type'] = Variable<String>(encounterType);
    if (!nullToAbsent || departmentId != null) {
      map['department_id'] = Variable<String>(departmentId);
    }
    if (!nullToAbsent || primaryClinicianId != null) {
      map['primary_clinician_id'] = Variable<String>(primaryClinicianId);
    }
    if (!nullToAbsent || chiefComplaint != null) {
      map['chief_complaint'] = Variable<String>(chiefComplaint);
    }
    if (!nullToAbsent || referralReason != null) {
      map['referral_reason'] = Variable<String>(referralReason);
    }
    if (!nullToAbsent || referredToDept != null) {
      map['referred_to_dept'] = Variable<String>(referredToDept);
    }
    if (!nullToAbsent || referredFromFacility != null) {
      map['referred_from_facility'] = Variable<String>(referredFromFacility);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<DateTime>(endTime);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || departmentName != null) {
      map['department_name'] = Variable<String>(departmentName);
    }
    if (!nullToAbsent || clinicianFullName != null) {
      map['clinician_full_name'] = Variable<String>(clinicianFullName);
    }
    return map;
  }

  LocalEncountersCompanion toCompanion(bool nullToAbsent) {
    return LocalEncountersCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: Value(patientId),
      encounterType: Value(encounterType),
      departmentId: departmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(departmentId),
      primaryClinicianId: primaryClinicianId == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryClinicianId),
      chiefComplaint: chiefComplaint == null && nullToAbsent
          ? const Value.absent()
          : Value(chiefComplaint),
      referralReason: referralReason == null && nullToAbsent
          ? const Value.absent()
          : Value(referralReason),
      referredToDept: referredToDept == null && nullToAbsent
          ? const Value.absent()
          : Value(referredToDept),
      referredFromFacility: referredFromFacility == null && nullToAbsent
          ? const Value.absent()
          : Value(referredFromFacility),
      status: Value(status),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      departmentName: departmentName == null && nullToAbsent
          ? const Value.absent()
          : Value(departmentName),
      clinicianFullName: clinicianFullName == null && nullToAbsent
          ? const Value.absent()
          : Value(clinicianFullName),
    );
  }

  factory LocalEncounter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalEncounter(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String>(json['patientId']),
      encounterType: serializer.fromJson<String>(json['encounterType']),
      departmentId: serializer.fromJson<String?>(json['departmentId']),
      primaryClinicianId: serializer.fromJson<String?>(
        json['primaryClinicianId'],
      ),
      chiefComplaint: serializer.fromJson<String?>(json['chiefComplaint']),
      referralReason: serializer.fromJson<String?>(json['referralReason']),
      referredToDept: serializer.fromJson<String?>(json['referredToDept']),
      referredFromFacility: serializer.fromJson<String?>(
        json['referredFromFacility'],
      ),
      status: serializer.fromJson<String>(json['status']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      endTime: serializer.fromJson<DateTime?>(json['endTime']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      departmentName: serializer.fromJson<String?>(json['departmentName']),
      clinicianFullName: serializer.fromJson<String?>(
        json['clinicianFullName'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String>(patientId),
      'encounterType': serializer.toJson<String>(encounterType),
      'departmentId': serializer.toJson<String?>(departmentId),
      'primaryClinicianId': serializer.toJson<String?>(primaryClinicianId),
      'chiefComplaint': serializer.toJson<String?>(chiefComplaint),
      'referralReason': serializer.toJson<String?>(referralReason),
      'referredToDept': serializer.toJson<String?>(referredToDept),
      'referredFromFacility': serializer.toJson<String?>(referredFromFacility),
      'status': serializer.toJson<String>(status),
      'outcome': serializer.toJson<String?>(outcome),
      'endTime': serializer.toJson<DateTime?>(endTime),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'departmentName': serializer.toJson<String?>(departmentName),
      'clinicianFullName': serializer.toJson<String?>(clinicianFullName),
    };
  }

  LocalEncounter copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    String? patientId,
    String? encounterType,
    Value<String?> departmentId = const Value.absent(),
    Value<String?> primaryClinicianId = const Value.absent(),
    Value<String?> chiefComplaint = const Value.absent(),
    Value<String?> referralReason = const Value.absent(),
    Value<String?> referredToDept = const Value.absent(),
    Value<String?> referredFromFacility = const Value.absent(),
    String? status,
    Value<String?> outcome = const Value.absent(),
    Value<DateTime?> endTime = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> departmentName = const Value.absent(),
    Value<String?> clinicianFullName = const Value.absent(),
  }) => LocalEncounter(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId ?? this.patientId,
    encounterType: encounterType ?? this.encounterType,
    departmentId: departmentId.present ? departmentId.value : this.departmentId,
    primaryClinicianId: primaryClinicianId.present
        ? primaryClinicianId.value
        : this.primaryClinicianId,
    chiefComplaint: chiefComplaint.present
        ? chiefComplaint.value
        : this.chiefComplaint,
    referralReason: referralReason.present
        ? referralReason.value
        : this.referralReason,
    referredToDept: referredToDept.present
        ? referredToDept.value
        : this.referredToDept,
    referredFromFacility: referredFromFacility.present
        ? referredFromFacility.value
        : this.referredFromFacility,
    status: status ?? this.status,
    outcome: outcome.present ? outcome.value : this.outcome,
    endTime: endTime.present ? endTime.value : this.endTime,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    departmentName: departmentName.present
        ? departmentName.value
        : this.departmentName,
    clinicianFullName: clinicianFullName.present
        ? clinicianFullName.value
        : this.clinicianFullName,
  );
  LocalEncounter copyWithCompanion(LocalEncountersCompanion data) {
    return LocalEncounter(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      encounterType: data.encounterType.present
          ? data.encounterType.value
          : this.encounterType,
      departmentId: data.departmentId.present
          ? data.departmentId.value
          : this.departmentId,
      primaryClinicianId: data.primaryClinicianId.present
          ? data.primaryClinicianId.value
          : this.primaryClinicianId,
      chiefComplaint: data.chiefComplaint.present
          ? data.chiefComplaint.value
          : this.chiefComplaint,
      referralReason: data.referralReason.present
          ? data.referralReason.value
          : this.referralReason,
      referredToDept: data.referredToDept.present
          ? data.referredToDept.value
          : this.referredToDept,
      referredFromFacility: data.referredFromFacility.present
          ? data.referredFromFacility.value
          : this.referredFromFacility,
      status: data.status.present ? data.status.value : this.status,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      departmentName: data.departmentName.present
          ? data.departmentName.value
          : this.departmentName,
      clinicianFullName: data.clinicianFullName.present
          ? data.clinicianFullName.value
          : this.clinicianFullName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalEncounter(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterType: $encounterType, ')
          ..write('departmentId: $departmentId, ')
          ..write('primaryClinicianId: $primaryClinicianId, ')
          ..write('chiefComplaint: $chiefComplaint, ')
          ..write('referralReason: $referralReason, ')
          ..write('referredToDept: $referredToDept, ')
          ..write('referredFromFacility: $referredFromFacility, ')
          ..write('status: $status, ')
          ..write('outcome: $outcome, ')
          ..write('endTime: $endTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('departmentName: $departmentName, ')
          ..write('clinicianFullName: $clinicianFullName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    patientId,
    encounterType,
    departmentId,
    primaryClinicianId,
    chiefComplaint,
    referralReason,
    referredToDept,
    referredFromFacility,
    status,
    outcome,
    endTime,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    departmentName,
    clinicianFullName,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalEncounter &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.encounterType == this.encounterType &&
          other.departmentId == this.departmentId &&
          other.primaryClinicianId == this.primaryClinicianId &&
          other.chiefComplaint == this.chiefComplaint &&
          other.referralReason == this.referralReason &&
          other.referredToDept == this.referredToDept &&
          other.referredFromFacility == this.referredFromFacility &&
          other.status == this.status &&
          other.outcome == this.outcome &&
          other.endTime == this.endTime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.departmentName == this.departmentName &&
          other.clinicianFullName == this.clinicianFullName);
}

class LocalEncountersCompanion extends UpdateCompanion<LocalEncounter> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String> patientId;
  final Value<String> encounterType;
  final Value<String?> departmentId;
  final Value<String?> primaryClinicianId;
  final Value<String?> chiefComplaint;
  final Value<String?> referralReason;
  final Value<String?> referredToDept;
  final Value<String?> referredFromFacility;
  final Value<String> status;
  final Value<String?> outcome;
  final Value<DateTime?> endTime;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> departmentName;
  final Value<String?> clinicianFullName;
  final Value<int> rowid;
  const LocalEncountersCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.encounterType = const Value.absent(),
    this.departmentId = const Value.absent(),
    this.primaryClinicianId = const Value.absent(),
    this.chiefComplaint = const Value.absent(),
    this.referralReason = const Value.absent(),
    this.referredToDept = const Value.absent(),
    this.referredFromFacility = const Value.absent(),
    this.status = const Value.absent(),
    this.outcome = const Value.absent(),
    this.endTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.departmentName = const Value.absent(),
    this.clinicianFullName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalEncountersCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    required String patientId,
    this.encounterType = const Value.absent(),
    this.departmentId = const Value.absent(),
    this.primaryClinicianId = const Value.absent(),
    this.chiefComplaint = const Value.absent(),
    this.referralReason = const Value.absent(),
    this.referredToDept = const Value.absent(),
    this.referredFromFacility = const Value.absent(),
    this.status = const Value.absent(),
    this.outcome = const Value.absent(),
    this.endTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.departmentName = const Value.absent(),
    this.clinicianFullName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId);
  static Insertable<LocalEncounter> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<String>? encounterType,
    Expression<String>? departmentId,
    Expression<String>? primaryClinicianId,
    Expression<String>? chiefComplaint,
    Expression<String>? referralReason,
    Expression<String>? referredToDept,
    Expression<String>? referredFromFacility,
    Expression<String>? status,
    Expression<String>? outcome,
    Expression<DateTime>? endTime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? departmentName,
    Expression<String>? clinicianFullName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (encounterType != null) 'encounter_type': encounterType,
      if (departmentId != null) 'department_id': departmentId,
      if (primaryClinicianId != null)
        'primary_clinician_id': primaryClinicianId,
      if (chiefComplaint != null) 'chief_complaint': chiefComplaint,
      if (referralReason != null) 'referral_reason': referralReason,
      if (referredToDept != null) 'referred_to_dept': referredToDept,
      if (referredFromFacility != null)
        'referred_from_facility': referredFromFacility,
      if (status != null) 'status': status,
      if (outcome != null) 'outcome': outcome,
      if (endTime != null) 'end_time': endTime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (departmentName != null) 'department_name': departmentName,
      if (clinicianFullName != null) 'clinician_full_name': clinicianFullName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalEncountersCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String>? patientId,
    Value<String>? encounterType,
    Value<String?>? departmentId,
    Value<String?>? primaryClinicianId,
    Value<String?>? chiefComplaint,
    Value<String?>? referralReason,
    Value<String?>? referredToDept,
    Value<String?>? referredFromFacility,
    Value<String>? status,
    Value<String?>? outcome,
    Value<DateTime?>? endTime,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? departmentName,
    Value<String?>? clinicianFullName,
    Value<int>? rowid,
  }) {
    return LocalEncountersCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      encounterType: encounterType ?? this.encounterType,
      departmentId: departmentId ?? this.departmentId,
      primaryClinicianId: primaryClinicianId ?? this.primaryClinicianId,
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      referralReason: referralReason ?? this.referralReason,
      referredToDept: referredToDept ?? this.referredToDept,
      referredFromFacility: referredFromFacility ?? this.referredFromFacility,
      status: status ?? this.status,
      outcome: outcome ?? this.outcome,
      endTime: endTime ?? this.endTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      departmentName: departmentName ?? this.departmentName,
      clinicianFullName: clinicianFullName ?? this.clinicianFullName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (encounterType.present) {
      map['encounter_type'] = Variable<String>(encounterType.value);
    }
    if (departmentId.present) {
      map['department_id'] = Variable<String>(departmentId.value);
    }
    if (primaryClinicianId.present) {
      map['primary_clinician_id'] = Variable<String>(primaryClinicianId.value);
    }
    if (chiefComplaint.present) {
      map['chief_complaint'] = Variable<String>(chiefComplaint.value);
    }
    if (referralReason.present) {
      map['referral_reason'] = Variable<String>(referralReason.value);
    }
    if (referredToDept.present) {
      map['referred_to_dept'] = Variable<String>(referredToDept.value);
    }
    if (referredFromFacility.present) {
      map['referred_from_facility'] = Variable<String>(
        referredFromFacility.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (departmentName.present) {
      map['department_name'] = Variable<String>(departmentName.value);
    }
    if (clinicianFullName.present) {
      map['clinician_full_name'] = Variable<String>(clinicianFullName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalEncountersCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterType: $encounterType, ')
          ..write('departmentId: $departmentId, ')
          ..write('primaryClinicianId: $primaryClinicianId, ')
          ..write('chiefComplaint: $chiefComplaint, ')
          ..write('referralReason: $referralReason, ')
          ..write('referredToDept: $referredToDept, ')
          ..write('referredFromFacility: $referredFromFacility, ')
          ..write('status: $status, ')
          ..write('outcome: $outcome, ')
          ..write('endTime: $endTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('departmentName: $departmentName, ')
          ..write('clinicianFullName: $clinicianFullName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalVitalsTable extends LocalVitals
    with TableInfo<$LocalVitalsTable, LocalVital> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalVitalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encounterIdMeta = const VerificationMeta(
    'encounterId',
  );
  @override
  late final GeneratedColumn<String> encounterId = GeneratedColumn<String>(
    'encounter_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temperatureMeta = const VerificationMeta(
    'temperature',
  );
  @override
  late final GeneratedColumn<double> temperature = GeneratedColumn<double>(
    'temperature',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpSystolicMeta = const VerificationMeta(
    'bpSystolic',
  );
  @override
  late final GeneratedColumn<int> bpSystolic = GeneratedColumn<int>(
    'bp_systolic',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpDiastolicMeta = const VerificationMeta(
    'bpDiastolic',
  );
  @override
  late final GeneratedColumn<int> bpDiastolic = GeneratedColumn<int>(
    'bp_diastolic',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseRateMeta = const VerificationMeta(
    'pulseRate',
  );
  @override
  late final GeneratedColumn<int> pulseRate = GeneratedColumn<int>(
    'pulse_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _respiratoryRateMeta = const VerificationMeta(
    'respiratoryRate',
  );
  @override
  late final GeneratedColumn<int> respiratoryRate = GeneratedColumn<int>(
    'respiratory_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oxygenSaturationMeta = const VerificationMeta(
    'oxygenSaturation',
  );
  @override
  late final GeneratedColumn<double> oxygenSaturation = GeneratedColumn<double>(
    'oxygen_saturation',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<double> height = GeneratedColumn<double>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bmiMeta = const VerificationMeta('bmi');
  @override
  late final GeneratedColumn<double> bmi = GeneratedColumn<double>(
    'bmi',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _painScoreMeta = const VerificationMeta(
    'painScore',
  );
  @override
  late final GeneratedColumn<int> painScore = GeneratedColumn<int>(
    'pain_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bloodGlucoseMeta = const VerificationMeta(
    'bloodGlucose',
  );
  @override
  late final GeneratedColumn<double> bloodGlucose = GeneratedColumn<double>(
    'blood_glucose',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gcsEyeMeta = const VerificationMeta('gcsEye');
  @override
  late final GeneratedColumn<int> gcsEye = GeneratedColumn<int>(
    'gcs_eye',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gcsVerbalMeta = const VerificationMeta(
    'gcsVerbal',
  );
  @override
  late final GeneratedColumn<int> gcsVerbal = GeneratedColumn<int>(
    'gcs_verbal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gcsMotorMeta = const VerificationMeta(
    'gcsMotor',
  );
  @override
  late final GeneratedColumn<int> gcsMotor = GeneratedColumn<int>(
    'gcs_motor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _earlyWarningScoreMeta = const VerificationMeta(
    'earlyWarningScore',
  );
  @override
  late final GeneratedColumn<int> earlyWarningScore = GeneratedColumn<int>(
    'early_warning_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _recordedByNameMeta = const VerificationMeta(
    'recordedByName',
  );
  @override
  late final GeneratedColumn<String> recordedByName = GeneratedColumn<String>(
    'recorded_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    encounterId,
    temperature,
    bpSystolic,
    bpDiastolic,
    pulseRate,
    respiratoryRate,
    oxygenSaturation,
    weight,
    height,
    bmi,
    painScore,
    bloodGlucose,
    gcsEye,
    gcsVerbal,
    gcsMotor,
    earlyWarningScore,
    position,
    notes,
    recordedAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    recordedByName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_vitals';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalVital> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('encounter_id')) {
      context.handle(
        _encounterIdMeta,
        encounterId.isAcceptableOrUnknown(
          data['encounter_id']!,
          _encounterIdMeta,
        ),
      );
    }
    if (data.containsKey('temperature')) {
      context.handle(
        _temperatureMeta,
        temperature.isAcceptableOrUnknown(
          data['temperature']!,
          _temperatureMeta,
        ),
      );
    }
    if (data.containsKey('bp_systolic')) {
      context.handle(
        _bpSystolicMeta,
        bpSystolic.isAcceptableOrUnknown(data['bp_systolic']!, _bpSystolicMeta),
      );
    }
    if (data.containsKey('bp_diastolic')) {
      context.handle(
        _bpDiastolicMeta,
        bpDiastolic.isAcceptableOrUnknown(
          data['bp_diastolic']!,
          _bpDiastolicMeta,
        ),
      );
    }
    if (data.containsKey('pulse_rate')) {
      context.handle(
        _pulseRateMeta,
        pulseRate.isAcceptableOrUnknown(data['pulse_rate']!, _pulseRateMeta),
      );
    }
    if (data.containsKey('respiratory_rate')) {
      context.handle(
        _respiratoryRateMeta,
        respiratoryRate.isAcceptableOrUnknown(
          data['respiratory_rate']!,
          _respiratoryRateMeta,
        ),
      );
    }
    if (data.containsKey('oxygen_saturation')) {
      context.handle(
        _oxygenSaturationMeta,
        oxygenSaturation.isAcceptableOrUnknown(
          data['oxygen_saturation']!,
          _oxygenSaturationMeta,
        ),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('bmi')) {
      context.handle(
        _bmiMeta,
        bmi.isAcceptableOrUnknown(data['bmi']!, _bmiMeta),
      );
    }
    if (data.containsKey('pain_score')) {
      context.handle(
        _painScoreMeta,
        painScore.isAcceptableOrUnknown(data['pain_score']!, _painScoreMeta),
      );
    }
    if (data.containsKey('blood_glucose')) {
      context.handle(
        _bloodGlucoseMeta,
        bloodGlucose.isAcceptableOrUnknown(
          data['blood_glucose']!,
          _bloodGlucoseMeta,
        ),
      );
    }
    if (data.containsKey('gcs_eye')) {
      context.handle(
        _gcsEyeMeta,
        gcsEye.isAcceptableOrUnknown(data['gcs_eye']!, _gcsEyeMeta),
      );
    }
    if (data.containsKey('gcs_verbal')) {
      context.handle(
        _gcsVerbalMeta,
        gcsVerbal.isAcceptableOrUnknown(data['gcs_verbal']!, _gcsVerbalMeta),
      );
    }
    if (data.containsKey('gcs_motor')) {
      context.handle(
        _gcsMotorMeta,
        gcsMotor.isAcceptableOrUnknown(data['gcs_motor']!, _gcsMotorMeta),
      );
    }
    if (data.containsKey('early_warning_score')) {
      context.handle(
        _earlyWarningScoreMeta,
        earlyWarningScore.isAcceptableOrUnknown(
          data['early_warning_score']!,
          _earlyWarningScoreMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('recorded_by_name')) {
      context.handle(
        _recordedByNameMeta,
        recordedByName.isAcceptableOrUnknown(
          data['recorded_by_name']!,
          _recordedByNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalVital map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalVital(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      encounterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encounter_id'],
      ),
      temperature: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature'],
      ),
      bpSystolic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bp_systolic'],
      ),
      bpDiastolic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bp_diastolic'],
      ),
      pulseRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_rate'],
      ),
      respiratoryRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}respiratory_rate'],
      ),
      oxygenSaturation: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}oxygen_saturation'],
      ),
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height'],
      ),
      bmi: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bmi'],
      ),
      painScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pain_score'],
      ),
      bloodGlucose: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}blood_glucose'],
      ),
      gcsEye: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gcs_eye'],
      ),
      gcsVerbal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gcs_verbal'],
      ),
      gcsMotor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gcs_motor'],
      ),
      earlyWarningScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}early_warning_score'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      recordedByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by_name'],
      ),
    );
  }

  @override
  $LocalVitalsTable createAlias(String alias) {
    return $LocalVitalsTable(attachedDatabase, alias);
  }
}

class LocalVital extends DataClass implements Insertable<LocalVital> {
  final String id;
  final String? localOnlyId;
  final String patientId;
  final String? encounterId;
  final double? temperature;
  final int? bpSystolic;
  final int? bpDiastolic;
  final int? pulseRate;
  final int? respiratoryRate;
  final double? oxygenSaturation;
  final double? weight;
  final double? height;
  final double? bmi;
  final int? painScore;
  final double? bloodGlucose;
  final int? gcsEye;
  final int? gcsVerbal;
  final int? gcsMotor;
  final int? earlyWarningScore;
  final String? position;
  final String? notes;
  final DateTime? recordedAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? recordedByName;
  const LocalVital({
    required this.id,
    this.localOnlyId,
    required this.patientId,
    this.encounterId,
    this.temperature,
    this.bpSystolic,
    this.bpDiastolic,
    this.pulseRate,
    this.respiratoryRate,
    this.oxygenSaturation,
    this.weight,
    this.height,
    this.bmi,
    this.painScore,
    this.bloodGlucose,
    this.gcsEye,
    this.gcsVerbal,
    this.gcsMotor,
    this.earlyWarningScore,
    this.position,
    this.notes,
    this.recordedAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.recordedByName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    map['patient_id'] = Variable<String>(patientId);
    if (!nullToAbsent || encounterId != null) {
      map['encounter_id'] = Variable<String>(encounterId);
    }
    if (!nullToAbsent || temperature != null) {
      map['temperature'] = Variable<double>(temperature);
    }
    if (!nullToAbsent || bpSystolic != null) {
      map['bp_systolic'] = Variable<int>(bpSystolic);
    }
    if (!nullToAbsent || bpDiastolic != null) {
      map['bp_diastolic'] = Variable<int>(bpDiastolic);
    }
    if (!nullToAbsent || pulseRate != null) {
      map['pulse_rate'] = Variable<int>(pulseRate);
    }
    if (!nullToAbsent || respiratoryRate != null) {
      map['respiratory_rate'] = Variable<int>(respiratoryRate);
    }
    if (!nullToAbsent || oxygenSaturation != null) {
      map['oxygen_saturation'] = Variable<double>(oxygenSaturation);
    }
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<double>(weight);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<double>(height);
    }
    if (!nullToAbsent || bmi != null) {
      map['bmi'] = Variable<double>(bmi);
    }
    if (!nullToAbsent || painScore != null) {
      map['pain_score'] = Variable<int>(painScore);
    }
    if (!nullToAbsent || bloodGlucose != null) {
      map['blood_glucose'] = Variable<double>(bloodGlucose);
    }
    if (!nullToAbsent || gcsEye != null) {
      map['gcs_eye'] = Variable<int>(gcsEye);
    }
    if (!nullToAbsent || gcsVerbal != null) {
      map['gcs_verbal'] = Variable<int>(gcsVerbal);
    }
    if (!nullToAbsent || gcsMotor != null) {
      map['gcs_motor'] = Variable<int>(gcsMotor);
    }
    if (!nullToAbsent || earlyWarningScore != null) {
      map['early_warning_score'] = Variable<int>(earlyWarningScore);
    }
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<String>(position);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || recordedAt != null) {
      map['recorded_at'] = Variable<DateTime>(recordedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || recordedByName != null) {
      map['recorded_by_name'] = Variable<String>(recordedByName);
    }
    return map;
  }

  LocalVitalsCompanion toCompanion(bool nullToAbsent) {
    return LocalVitalsCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: Value(patientId),
      encounterId: encounterId == null && nullToAbsent
          ? const Value.absent()
          : Value(encounterId),
      temperature: temperature == null && nullToAbsent
          ? const Value.absent()
          : Value(temperature),
      bpSystolic: bpSystolic == null && nullToAbsent
          ? const Value.absent()
          : Value(bpSystolic),
      bpDiastolic: bpDiastolic == null && nullToAbsent
          ? const Value.absent()
          : Value(bpDiastolic),
      pulseRate: pulseRate == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseRate),
      respiratoryRate: respiratoryRate == null && nullToAbsent
          ? const Value.absent()
          : Value(respiratoryRate),
      oxygenSaturation: oxygenSaturation == null && nullToAbsent
          ? const Value.absent()
          : Value(oxygenSaturation),
      weight: weight == null && nullToAbsent
          ? const Value.absent()
          : Value(weight),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      bmi: bmi == null && nullToAbsent ? const Value.absent() : Value(bmi),
      painScore: painScore == null && nullToAbsent
          ? const Value.absent()
          : Value(painScore),
      bloodGlucose: bloodGlucose == null && nullToAbsent
          ? const Value.absent()
          : Value(bloodGlucose),
      gcsEye: gcsEye == null && nullToAbsent
          ? const Value.absent()
          : Value(gcsEye),
      gcsVerbal: gcsVerbal == null && nullToAbsent
          ? const Value.absent()
          : Value(gcsVerbal),
      gcsMotor: gcsMotor == null && nullToAbsent
          ? const Value.absent()
          : Value(gcsMotor),
      earlyWarningScore: earlyWarningScore == null && nullToAbsent
          ? const Value.absent()
          : Value(earlyWarningScore),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      recordedAt: recordedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      recordedByName: recordedByName == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedByName),
    );
  }

  factory LocalVital.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalVital(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String>(json['patientId']),
      encounterId: serializer.fromJson<String?>(json['encounterId']),
      temperature: serializer.fromJson<double?>(json['temperature']),
      bpSystolic: serializer.fromJson<int?>(json['bpSystolic']),
      bpDiastolic: serializer.fromJson<int?>(json['bpDiastolic']),
      pulseRate: serializer.fromJson<int?>(json['pulseRate']),
      respiratoryRate: serializer.fromJson<int?>(json['respiratoryRate']),
      oxygenSaturation: serializer.fromJson<double?>(json['oxygenSaturation']),
      weight: serializer.fromJson<double?>(json['weight']),
      height: serializer.fromJson<double?>(json['height']),
      bmi: serializer.fromJson<double?>(json['bmi']),
      painScore: serializer.fromJson<int?>(json['painScore']),
      bloodGlucose: serializer.fromJson<double?>(json['bloodGlucose']),
      gcsEye: serializer.fromJson<int?>(json['gcsEye']),
      gcsVerbal: serializer.fromJson<int?>(json['gcsVerbal']),
      gcsMotor: serializer.fromJson<int?>(json['gcsMotor']),
      earlyWarningScore: serializer.fromJson<int?>(json['earlyWarningScore']),
      position: serializer.fromJson<String?>(json['position']),
      notes: serializer.fromJson<String?>(json['notes']),
      recordedAt: serializer.fromJson<DateTime?>(json['recordedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      recordedByName: serializer.fromJson<String?>(json['recordedByName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String>(patientId),
      'encounterId': serializer.toJson<String?>(encounterId),
      'temperature': serializer.toJson<double?>(temperature),
      'bpSystolic': serializer.toJson<int?>(bpSystolic),
      'bpDiastolic': serializer.toJson<int?>(bpDiastolic),
      'pulseRate': serializer.toJson<int?>(pulseRate),
      'respiratoryRate': serializer.toJson<int?>(respiratoryRate),
      'oxygenSaturation': serializer.toJson<double?>(oxygenSaturation),
      'weight': serializer.toJson<double?>(weight),
      'height': serializer.toJson<double?>(height),
      'bmi': serializer.toJson<double?>(bmi),
      'painScore': serializer.toJson<int?>(painScore),
      'bloodGlucose': serializer.toJson<double?>(bloodGlucose),
      'gcsEye': serializer.toJson<int?>(gcsEye),
      'gcsVerbal': serializer.toJson<int?>(gcsVerbal),
      'gcsMotor': serializer.toJson<int?>(gcsMotor),
      'earlyWarningScore': serializer.toJson<int?>(earlyWarningScore),
      'position': serializer.toJson<String?>(position),
      'notes': serializer.toJson<String?>(notes),
      'recordedAt': serializer.toJson<DateTime?>(recordedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'recordedByName': serializer.toJson<String?>(recordedByName),
    };
  }

  LocalVital copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    String? patientId,
    Value<String?> encounterId = const Value.absent(),
    Value<double?> temperature = const Value.absent(),
    Value<int?> bpSystolic = const Value.absent(),
    Value<int?> bpDiastolic = const Value.absent(),
    Value<int?> pulseRate = const Value.absent(),
    Value<int?> respiratoryRate = const Value.absent(),
    Value<double?> oxygenSaturation = const Value.absent(),
    Value<double?> weight = const Value.absent(),
    Value<double?> height = const Value.absent(),
    Value<double?> bmi = const Value.absent(),
    Value<int?> painScore = const Value.absent(),
    Value<double?> bloodGlucose = const Value.absent(),
    Value<int?> gcsEye = const Value.absent(),
    Value<int?> gcsVerbal = const Value.absent(),
    Value<int?> gcsMotor = const Value.absent(),
    Value<int?> earlyWarningScore = const Value.absent(),
    Value<String?> position = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> recordedAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> recordedByName = const Value.absent(),
  }) => LocalVital(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId ?? this.patientId,
    encounterId: encounterId.present ? encounterId.value : this.encounterId,
    temperature: temperature.present ? temperature.value : this.temperature,
    bpSystolic: bpSystolic.present ? bpSystolic.value : this.bpSystolic,
    bpDiastolic: bpDiastolic.present ? bpDiastolic.value : this.bpDiastolic,
    pulseRate: pulseRate.present ? pulseRate.value : this.pulseRate,
    respiratoryRate: respiratoryRate.present
        ? respiratoryRate.value
        : this.respiratoryRate,
    oxygenSaturation: oxygenSaturation.present
        ? oxygenSaturation.value
        : this.oxygenSaturation,
    weight: weight.present ? weight.value : this.weight,
    height: height.present ? height.value : this.height,
    bmi: bmi.present ? bmi.value : this.bmi,
    painScore: painScore.present ? painScore.value : this.painScore,
    bloodGlucose: bloodGlucose.present ? bloodGlucose.value : this.bloodGlucose,
    gcsEye: gcsEye.present ? gcsEye.value : this.gcsEye,
    gcsVerbal: gcsVerbal.present ? gcsVerbal.value : this.gcsVerbal,
    gcsMotor: gcsMotor.present ? gcsMotor.value : this.gcsMotor,
    earlyWarningScore: earlyWarningScore.present
        ? earlyWarningScore.value
        : this.earlyWarningScore,
    position: position.present ? position.value : this.position,
    notes: notes.present ? notes.value : this.notes,
    recordedAt: recordedAt.present ? recordedAt.value : this.recordedAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    recordedByName: recordedByName.present
        ? recordedByName.value
        : this.recordedByName,
  );
  LocalVital copyWithCompanion(LocalVitalsCompanion data) {
    return LocalVital(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      encounterId: data.encounterId.present
          ? data.encounterId.value
          : this.encounterId,
      temperature: data.temperature.present
          ? data.temperature.value
          : this.temperature,
      bpSystolic: data.bpSystolic.present
          ? data.bpSystolic.value
          : this.bpSystolic,
      bpDiastolic: data.bpDiastolic.present
          ? data.bpDiastolic.value
          : this.bpDiastolic,
      pulseRate: data.pulseRate.present ? data.pulseRate.value : this.pulseRate,
      respiratoryRate: data.respiratoryRate.present
          ? data.respiratoryRate.value
          : this.respiratoryRate,
      oxygenSaturation: data.oxygenSaturation.present
          ? data.oxygenSaturation.value
          : this.oxygenSaturation,
      weight: data.weight.present ? data.weight.value : this.weight,
      height: data.height.present ? data.height.value : this.height,
      bmi: data.bmi.present ? data.bmi.value : this.bmi,
      painScore: data.painScore.present ? data.painScore.value : this.painScore,
      bloodGlucose: data.bloodGlucose.present
          ? data.bloodGlucose.value
          : this.bloodGlucose,
      gcsEye: data.gcsEye.present ? data.gcsEye.value : this.gcsEye,
      gcsVerbal: data.gcsVerbal.present ? data.gcsVerbal.value : this.gcsVerbal,
      gcsMotor: data.gcsMotor.present ? data.gcsMotor.value : this.gcsMotor,
      earlyWarningScore: data.earlyWarningScore.present
          ? data.earlyWarningScore.value
          : this.earlyWarningScore,
      position: data.position.present ? data.position.value : this.position,
      notes: data.notes.present ? data.notes.value : this.notes,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      recordedByName: data.recordedByName.present
          ? data.recordedByName.value
          : this.recordedByName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalVital(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterId: $encounterId, ')
          ..write('temperature: $temperature, ')
          ..write('bpSystolic: $bpSystolic, ')
          ..write('bpDiastolic: $bpDiastolic, ')
          ..write('pulseRate: $pulseRate, ')
          ..write('respiratoryRate: $respiratoryRate, ')
          ..write('oxygenSaturation: $oxygenSaturation, ')
          ..write('weight: $weight, ')
          ..write('height: $height, ')
          ..write('bmi: $bmi, ')
          ..write('painScore: $painScore, ')
          ..write('bloodGlucose: $bloodGlucose, ')
          ..write('gcsEye: $gcsEye, ')
          ..write('gcsVerbal: $gcsVerbal, ')
          ..write('gcsMotor: $gcsMotor, ')
          ..write('earlyWarningScore: $earlyWarningScore, ')
          ..write('position: $position, ')
          ..write('notes: $notes, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('recordedByName: $recordedByName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    patientId,
    encounterId,
    temperature,
    bpSystolic,
    bpDiastolic,
    pulseRate,
    respiratoryRate,
    oxygenSaturation,
    weight,
    height,
    bmi,
    painScore,
    bloodGlucose,
    gcsEye,
    gcsVerbal,
    gcsMotor,
    earlyWarningScore,
    position,
    notes,
    recordedAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    recordedByName,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalVital &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.encounterId == this.encounterId &&
          other.temperature == this.temperature &&
          other.bpSystolic == this.bpSystolic &&
          other.bpDiastolic == this.bpDiastolic &&
          other.pulseRate == this.pulseRate &&
          other.respiratoryRate == this.respiratoryRate &&
          other.oxygenSaturation == this.oxygenSaturation &&
          other.weight == this.weight &&
          other.height == this.height &&
          other.bmi == this.bmi &&
          other.painScore == this.painScore &&
          other.bloodGlucose == this.bloodGlucose &&
          other.gcsEye == this.gcsEye &&
          other.gcsVerbal == this.gcsVerbal &&
          other.gcsMotor == this.gcsMotor &&
          other.earlyWarningScore == this.earlyWarningScore &&
          other.position == this.position &&
          other.notes == this.notes &&
          other.recordedAt == this.recordedAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.recordedByName == this.recordedByName);
}

class LocalVitalsCompanion extends UpdateCompanion<LocalVital> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String> patientId;
  final Value<String?> encounterId;
  final Value<double?> temperature;
  final Value<int?> bpSystolic;
  final Value<int?> bpDiastolic;
  final Value<int?> pulseRate;
  final Value<int?> respiratoryRate;
  final Value<double?> oxygenSaturation;
  final Value<double?> weight;
  final Value<double?> height;
  final Value<double?> bmi;
  final Value<int?> painScore;
  final Value<double?> bloodGlucose;
  final Value<int?> gcsEye;
  final Value<int?> gcsVerbal;
  final Value<int?> gcsMotor;
  final Value<int?> earlyWarningScore;
  final Value<String?> position;
  final Value<String?> notes;
  final Value<DateTime?> recordedAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> recordedByName;
  final Value<int> rowid;
  const LocalVitalsCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.encounterId = const Value.absent(),
    this.temperature = const Value.absent(),
    this.bpSystolic = const Value.absent(),
    this.bpDiastolic = const Value.absent(),
    this.pulseRate = const Value.absent(),
    this.respiratoryRate = const Value.absent(),
    this.oxygenSaturation = const Value.absent(),
    this.weight = const Value.absent(),
    this.height = const Value.absent(),
    this.bmi = const Value.absent(),
    this.painScore = const Value.absent(),
    this.bloodGlucose = const Value.absent(),
    this.gcsEye = const Value.absent(),
    this.gcsVerbal = const Value.absent(),
    this.gcsMotor = const Value.absent(),
    this.earlyWarningScore = const Value.absent(),
    this.position = const Value.absent(),
    this.notes = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.recordedByName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalVitalsCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    required String patientId,
    this.encounterId = const Value.absent(),
    this.temperature = const Value.absent(),
    this.bpSystolic = const Value.absent(),
    this.bpDiastolic = const Value.absent(),
    this.pulseRate = const Value.absent(),
    this.respiratoryRate = const Value.absent(),
    this.oxygenSaturation = const Value.absent(),
    this.weight = const Value.absent(),
    this.height = const Value.absent(),
    this.bmi = const Value.absent(),
    this.painScore = const Value.absent(),
    this.bloodGlucose = const Value.absent(),
    this.gcsEye = const Value.absent(),
    this.gcsVerbal = const Value.absent(),
    this.gcsMotor = const Value.absent(),
    this.earlyWarningScore = const Value.absent(),
    this.position = const Value.absent(),
    this.notes = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.recordedByName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId);
  static Insertable<LocalVital> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<String>? encounterId,
    Expression<double>? temperature,
    Expression<int>? bpSystolic,
    Expression<int>? bpDiastolic,
    Expression<int>? pulseRate,
    Expression<int>? respiratoryRate,
    Expression<double>? oxygenSaturation,
    Expression<double>? weight,
    Expression<double>? height,
    Expression<double>? bmi,
    Expression<int>? painScore,
    Expression<double>? bloodGlucose,
    Expression<int>? gcsEye,
    Expression<int>? gcsVerbal,
    Expression<int>? gcsMotor,
    Expression<int>? earlyWarningScore,
    Expression<String>? position,
    Expression<String>? notes,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? recordedByName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (encounterId != null) 'encounter_id': encounterId,
      if (temperature != null) 'temperature': temperature,
      if (bpSystolic != null) 'bp_systolic': bpSystolic,
      if (bpDiastolic != null) 'bp_diastolic': bpDiastolic,
      if (pulseRate != null) 'pulse_rate': pulseRate,
      if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
      if (oxygenSaturation != null) 'oxygen_saturation': oxygenSaturation,
      if (weight != null) 'weight': weight,
      if (height != null) 'height': height,
      if (bmi != null) 'bmi': bmi,
      if (painScore != null) 'pain_score': painScore,
      if (bloodGlucose != null) 'blood_glucose': bloodGlucose,
      if (gcsEye != null) 'gcs_eye': gcsEye,
      if (gcsVerbal != null) 'gcs_verbal': gcsVerbal,
      if (gcsMotor != null) 'gcs_motor': gcsMotor,
      if (earlyWarningScore != null) 'early_warning_score': earlyWarningScore,
      if (position != null) 'position': position,
      if (notes != null) 'notes': notes,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (recordedByName != null) 'recorded_by_name': recordedByName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalVitalsCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String>? patientId,
    Value<String?>? encounterId,
    Value<double?>? temperature,
    Value<int?>? bpSystolic,
    Value<int?>? bpDiastolic,
    Value<int?>? pulseRate,
    Value<int?>? respiratoryRate,
    Value<double?>? oxygenSaturation,
    Value<double?>? weight,
    Value<double?>? height,
    Value<double?>? bmi,
    Value<int?>? painScore,
    Value<double?>? bloodGlucose,
    Value<int?>? gcsEye,
    Value<int?>? gcsVerbal,
    Value<int?>? gcsMotor,
    Value<int?>? earlyWarningScore,
    Value<String?>? position,
    Value<String?>? notes,
    Value<DateTime?>? recordedAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? recordedByName,
    Value<int>? rowid,
  }) {
    return LocalVitalsCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      encounterId: encounterId ?? this.encounterId,
      temperature: temperature ?? this.temperature,
      bpSystolic: bpSystolic ?? this.bpSystolic,
      bpDiastolic: bpDiastolic ?? this.bpDiastolic,
      pulseRate: pulseRate ?? this.pulseRate,
      respiratoryRate: respiratoryRate ?? this.respiratoryRate,
      oxygenSaturation: oxygenSaturation ?? this.oxygenSaturation,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      bmi: bmi ?? this.bmi,
      painScore: painScore ?? this.painScore,
      bloodGlucose: bloodGlucose ?? this.bloodGlucose,
      gcsEye: gcsEye ?? this.gcsEye,
      gcsVerbal: gcsVerbal ?? this.gcsVerbal,
      gcsMotor: gcsMotor ?? this.gcsMotor,
      earlyWarningScore: earlyWarningScore ?? this.earlyWarningScore,
      position: position ?? this.position,
      notes: notes ?? this.notes,
      recordedAt: recordedAt ?? this.recordedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      recordedByName: recordedByName ?? this.recordedByName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (encounterId.present) {
      map['encounter_id'] = Variable<String>(encounterId.value);
    }
    if (temperature.present) {
      map['temperature'] = Variable<double>(temperature.value);
    }
    if (bpSystolic.present) {
      map['bp_systolic'] = Variable<int>(bpSystolic.value);
    }
    if (bpDiastolic.present) {
      map['bp_diastolic'] = Variable<int>(bpDiastolic.value);
    }
    if (pulseRate.present) {
      map['pulse_rate'] = Variable<int>(pulseRate.value);
    }
    if (respiratoryRate.present) {
      map['respiratory_rate'] = Variable<int>(respiratoryRate.value);
    }
    if (oxygenSaturation.present) {
      map['oxygen_saturation'] = Variable<double>(oxygenSaturation.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (height.present) {
      map['height'] = Variable<double>(height.value);
    }
    if (bmi.present) {
      map['bmi'] = Variable<double>(bmi.value);
    }
    if (painScore.present) {
      map['pain_score'] = Variable<int>(painScore.value);
    }
    if (bloodGlucose.present) {
      map['blood_glucose'] = Variable<double>(bloodGlucose.value);
    }
    if (gcsEye.present) {
      map['gcs_eye'] = Variable<int>(gcsEye.value);
    }
    if (gcsVerbal.present) {
      map['gcs_verbal'] = Variable<int>(gcsVerbal.value);
    }
    if (gcsMotor.present) {
      map['gcs_motor'] = Variable<int>(gcsMotor.value);
    }
    if (earlyWarningScore.present) {
      map['early_warning_score'] = Variable<int>(earlyWarningScore.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (recordedByName.present) {
      map['recorded_by_name'] = Variable<String>(recordedByName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalVitalsCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterId: $encounterId, ')
          ..write('temperature: $temperature, ')
          ..write('bpSystolic: $bpSystolic, ')
          ..write('bpDiastolic: $bpDiastolic, ')
          ..write('pulseRate: $pulseRate, ')
          ..write('respiratoryRate: $respiratoryRate, ')
          ..write('oxygenSaturation: $oxygenSaturation, ')
          ..write('weight: $weight, ')
          ..write('height: $height, ')
          ..write('bmi: $bmi, ')
          ..write('painScore: $painScore, ')
          ..write('bloodGlucose: $bloodGlucose, ')
          ..write('gcsEye: $gcsEye, ')
          ..write('gcsVerbal: $gcsVerbal, ')
          ..write('gcsMotor: $gcsMotor, ')
          ..write('earlyWarningScore: $earlyWarningScore, ')
          ..write('position: $position, ')
          ..write('notes: $notes, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('recordedByName: $recordedByName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalLabOrdersTable extends LocalLabOrders
    with TableInfo<$LocalLabOrdersTable, LocalLabOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalLabOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localOnlyIdMeta = const VerificationMeta(
    'localOnlyId',
  );
  @override
  late final GeneratedColumn<String> localOnlyId = GeneratedColumn<String>(
    'local_only_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encounterIdMeta = const VerificationMeta(
    'encounterId',
  );
  @override
  late final GeneratedColumn<String> encounterId = GeneratedColumn<String>(
    'encounter_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _panelIdMeta = const VerificationMeta(
    'panelId',
  );
  @override
  late final GeneratedColumn<String> panelId = GeneratedColumn<String>(
    'panel_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _testNameMeta = const VerificationMeta(
    'testName',
  );
  @override
  late final GeneratedColumn<String> testName = GeneratedColumn<String>(
    'test_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clinicalIndicationMeta =
      const VerificationMeta('clinicalIndication');
  @override
  late final GeneratedColumn<String> clinicalIndication =
      GeneratedColumn<String>(
        'clinical_indication',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('routine'),
  );
  static const VerificationMeta _sampleTypeMeta = const VerificationMeta(
    'sampleType',
  );
  @override
  late final GeneratedColumn<String> sampleType = GeneratedColumn<String>(
    'sample_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ordered'),
  );
  static const VerificationMeta _specimenCollectedAtMeta =
      const VerificationMeta('specimenCollectedAt');
  @override
  late final GeneratedColumn<DateTime> specimenCollectedAt =
      GeneratedColumn<DateTime>(
        'specimen_collected_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _specimenReceivedAtMeta =
      const VerificationMeta('specimenReceivedAt');
  @override
  late final GeneratedColumn<DateTime> specimenReceivedAt =
      GeneratedColumn<DateTime>(
        'specimen_received_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _orderedByMeta = const VerificationMeta(
    'orderedBy',
  );
  @override
  late final GeneratedColumn<String> orderedBy = GeneratedColumn<String>(
    'ordered_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasPendingChangesMeta = const VerificationMeta(
    'hasPendingChanges',
  );
  @override
  late final GeneratedColumn<bool> hasPendingChanges = GeneratedColumn<bool>(
    'has_pending_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pending_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _patientFirstNameMeta = const VerificationMeta(
    'patientFirstName',
  );
  @override
  late final GeneratedColumn<String> patientFirstName = GeneratedColumn<String>(
    'patient_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientLastNameMeta = const VerificationMeta(
    'patientLastName',
  );
  @override
  late final GeneratedColumn<String> patientLastName = GeneratedColumn<String>(
    'patient_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientHospitalNoMeta = const VerificationMeta(
    'patientHospitalNo',
  );
  @override
  late final GeneratedColumn<String> patientHospitalNo =
      GeneratedColumn<String>(
        'patient_hospital_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _orderedByNameMeta = const VerificationMeta(
    'orderedByName',
  );
  @override
  late final GeneratedColumn<String> orderedByName = GeneratedColumn<String>(
    'ordered_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localOnlyId,
    patientId,
    encounterId,
    panelId,
    testName,
    clinicalIndication,
    priority,
    sampleType,
    status,
    specimenCollectedAt,
    specimenReceivedAt,
    orderedBy,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    orderedByName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_lab_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalLabOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_only_id')) {
      context.handle(
        _localOnlyIdMeta,
        localOnlyId.isAcceptableOrUnknown(
          data['local_only_id']!,
          _localOnlyIdMeta,
        ),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('encounter_id')) {
      context.handle(
        _encounterIdMeta,
        encounterId.isAcceptableOrUnknown(
          data['encounter_id']!,
          _encounterIdMeta,
        ),
      );
    }
    if (data.containsKey('panel_id')) {
      context.handle(
        _panelIdMeta,
        panelId.isAcceptableOrUnknown(data['panel_id']!, _panelIdMeta),
      );
    }
    if (data.containsKey('test_name')) {
      context.handle(
        _testNameMeta,
        testName.isAcceptableOrUnknown(data['test_name']!, _testNameMeta),
      );
    }
    if (data.containsKey('clinical_indication')) {
      context.handle(
        _clinicalIndicationMeta,
        clinicalIndication.isAcceptableOrUnknown(
          data['clinical_indication']!,
          _clinicalIndicationMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('sample_type')) {
      context.handle(
        _sampleTypeMeta,
        sampleType.isAcceptableOrUnknown(data['sample_type']!, _sampleTypeMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('specimen_collected_at')) {
      context.handle(
        _specimenCollectedAtMeta,
        specimenCollectedAt.isAcceptableOrUnknown(
          data['specimen_collected_at']!,
          _specimenCollectedAtMeta,
        ),
      );
    }
    if (data.containsKey('specimen_received_at')) {
      context.handle(
        _specimenReceivedAtMeta,
        specimenReceivedAt.isAcceptableOrUnknown(
          data['specimen_received_at']!,
          _specimenReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('ordered_by')) {
      context.handle(
        _orderedByMeta,
        orderedBy.isAcceptableOrUnknown(data['ordered_by']!, _orderedByMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('has_pending_changes')) {
      context.handle(
        _hasPendingChangesMeta,
        hasPendingChanges.isAcceptableOrUnknown(
          data['has_pending_changes']!,
          _hasPendingChangesMeta,
        ),
      );
    }
    if (data.containsKey('patient_first_name')) {
      context.handle(
        _patientFirstNameMeta,
        patientFirstName.isAcceptableOrUnknown(
          data['patient_first_name']!,
          _patientFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_last_name')) {
      context.handle(
        _patientLastNameMeta,
        patientLastName.isAcceptableOrUnknown(
          data['patient_last_name']!,
          _patientLastNameMeta,
        ),
      );
    }
    if (data.containsKey('patient_hospital_no')) {
      context.handle(
        _patientHospitalNoMeta,
        patientHospitalNo.isAcceptableOrUnknown(
          data['patient_hospital_no']!,
          _patientHospitalNoMeta,
        ),
      );
    }
    if (data.containsKey('ordered_by_name')) {
      context.handle(
        _orderedByNameMeta,
        orderedByName.isAcceptableOrUnknown(
          data['ordered_by_name']!,
          _orderedByNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalLabOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalLabOrder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      localOnlyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_only_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      encounterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encounter_id'],
      ),
      panelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}panel_id'],
      ),
      testName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_name'],
      ),
      clinicalIndication: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinical_indication'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      sampleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_type'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      specimenCollectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}specimen_collected_at'],
      ),
      specimenReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}specimen_received_at'],
      ),
      orderedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ordered_by'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      hasPendingChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pending_changes'],
      )!,
      patientFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_first_name'],
      ),
      patientLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_last_name'],
      ),
      patientHospitalNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_hospital_no'],
      ),
      orderedByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ordered_by_name'],
      ),
    );
  }

  @override
  $LocalLabOrdersTable createAlias(String alias) {
    return $LocalLabOrdersTable(attachedDatabase, alias);
  }
}

class LocalLabOrder extends DataClass implements Insertable<LocalLabOrder> {
  final String id;
  final String? localOnlyId;
  final String patientId;
  final String? encounterId;
  final String? panelId;
  final String? testName;
  final String? clinicalIndication;
  final String priority;
  final String? sampleType;
  final String status;
  final DateTime? specimenCollectedAt;
  final DateTime? specimenReceivedAt;
  final String? orderedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;
  final bool hasPendingChanges;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientHospitalNo;
  final String? orderedByName;
  const LocalLabOrder({
    required this.id,
    this.localOnlyId,
    required this.patientId,
    this.encounterId,
    this.panelId,
    this.testName,
    this.clinicalIndication,
    required this.priority,
    this.sampleType,
    required this.status,
    this.specimenCollectedAt,
    this.specimenReceivedAt,
    this.orderedBy,
    this.createdAt,
    this.updatedAt,
    required this.version,
    required this.hasPendingChanges,
    this.patientFirstName,
    this.patientLastName,
    this.patientHospitalNo,
    this.orderedByName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || localOnlyId != null) {
      map['local_only_id'] = Variable<String>(localOnlyId);
    }
    map['patient_id'] = Variable<String>(patientId);
    if (!nullToAbsent || encounterId != null) {
      map['encounter_id'] = Variable<String>(encounterId);
    }
    if (!nullToAbsent || panelId != null) {
      map['panel_id'] = Variable<String>(panelId);
    }
    if (!nullToAbsent || testName != null) {
      map['test_name'] = Variable<String>(testName);
    }
    if (!nullToAbsent || clinicalIndication != null) {
      map['clinical_indication'] = Variable<String>(clinicalIndication);
    }
    map['priority'] = Variable<String>(priority);
    if (!nullToAbsent || sampleType != null) {
      map['sample_type'] = Variable<String>(sampleType);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || specimenCollectedAt != null) {
      map['specimen_collected_at'] = Variable<DateTime>(specimenCollectedAt);
    }
    if (!nullToAbsent || specimenReceivedAt != null) {
      map['specimen_received_at'] = Variable<DateTime>(specimenReceivedAt);
    }
    if (!nullToAbsent || orderedBy != null) {
      map['ordered_by'] = Variable<String>(orderedBy);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['version'] = Variable<int>(version);
    map['has_pending_changes'] = Variable<bool>(hasPendingChanges);
    if (!nullToAbsent || patientFirstName != null) {
      map['patient_first_name'] = Variable<String>(patientFirstName);
    }
    if (!nullToAbsent || patientLastName != null) {
      map['patient_last_name'] = Variable<String>(patientLastName);
    }
    if (!nullToAbsent || patientHospitalNo != null) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo);
    }
    if (!nullToAbsent || orderedByName != null) {
      map['ordered_by_name'] = Variable<String>(orderedByName);
    }
    return map;
  }

  LocalLabOrdersCompanion toCompanion(bool nullToAbsent) {
    return LocalLabOrdersCompanion(
      id: Value(id),
      localOnlyId: localOnlyId == null && nullToAbsent
          ? const Value.absent()
          : Value(localOnlyId),
      patientId: Value(patientId),
      encounterId: encounterId == null && nullToAbsent
          ? const Value.absent()
          : Value(encounterId),
      panelId: panelId == null && nullToAbsent
          ? const Value.absent()
          : Value(panelId),
      testName: testName == null && nullToAbsent
          ? const Value.absent()
          : Value(testName),
      clinicalIndication: clinicalIndication == null && nullToAbsent
          ? const Value.absent()
          : Value(clinicalIndication),
      priority: Value(priority),
      sampleType: sampleType == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleType),
      status: Value(status),
      specimenCollectedAt: specimenCollectedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(specimenCollectedAt),
      specimenReceivedAt: specimenReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(specimenReceivedAt),
      orderedBy: orderedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(orderedBy),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      version: Value(version),
      hasPendingChanges: Value(hasPendingChanges),
      patientFirstName: patientFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientFirstName),
      patientLastName: patientLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(patientLastName),
      patientHospitalNo: patientHospitalNo == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHospitalNo),
      orderedByName: orderedByName == null && nullToAbsent
          ? const Value.absent()
          : Value(orderedByName),
    );
  }

  factory LocalLabOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalLabOrder(
      id: serializer.fromJson<String>(json['id']),
      localOnlyId: serializer.fromJson<String?>(json['localOnlyId']),
      patientId: serializer.fromJson<String>(json['patientId']),
      encounterId: serializer.fromJson<String?>(json['encounterId']),
      panelId: serializer.fromJson<String?>(json['panelId']),
      testName: serializer.fromJson<String?>(json['testName']),
      clinicalIndication: serializer.fromJson<String?>(
        json['clinicalIndication'],
      ),
      priority: serializer.fromJson<String>(json['priority']),
      sampleType: serializer.fromJson<String?>(json['sampleType']),
      status: serializer.fromJson<String>(json['status']),
      specimenCollectedAt: serializer.fromJson<DateTime?>(
        json['specimenCollectedAt'],
      ),
      specimenReceivedAt: serializer.fromJson<DateTime?>(
        json['specimenReceivedAt'],
      ),
      orderedBy: serializer.fromJson<String?>(json['orderedBy']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      hasPendingChanges: serializer.fromJson<bool>(json['hasPendingChanges']),
      patientFirstName: serializer.fromJson<String?>(json['patientFirstName']),
      patientLastName: serializer.fromJson<String?>(json['patientLastName']),
      patientHospitalNo: serializer.fromJson<String?>(
        json['patientHospitalNo'],
      ),
      orderedByName: serializer.fromJson<String?>(json['orderedByName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localOnlyId': serializer.toJson<String?>(localOnlyId),
      'patientId': serializer.toJson<String>(patientId),
      'encounterId': serializer.toJson<String?>(encounterId),
      'panelId': serializer.toJson<String?>(panelId),
      'testName': serializer.toJson<String?>(testName),
      'clinicalIndication': serializer.toJson<String?>(clinicalIndication),
      'priority': serializer.toJson<String>(priority),
      'sampleType': serializer.toJson<String?>(sampleType),
      'status': serializer.toJson<String>(status),
      'specimenCollectedAt': serializer.toJson<DateTime?>(specimenCollectedAt),
      'specimenReceivedAt': serializer.toJson<DateTime?>(specimenReceivedAt),
      'orderedBy': serializer.toJson<String?>(orderedBy),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'version': serializer.toJson<int>(version),
      'hasPendingChanges': serializer.toJson<bool>(hasPendingChanges),
      'patientFirstName': serializer.toJson<String?>(patientFirstName),
      'patientLastName': serializer.toJson<String?>(patientLastName),
      'patientHospitalNo': serializer.toJson<String?>(patientHospitalNo),
      'orderedByName': serializer.toJson<String?>(orderedByName),
    };
  }

  LocalLabOrder copyWith({
    String? id,
    Value<String?> localOnlyId = const Value.absent(),
    String? patientId,
    Value<String?> encounterId = const Value.absent(),
    Value<String?> panelId = const Value.absent(),
    Value<String?> testName = const Value.absent(),
    Value<String?> clinicalIndication = const Value.absent(),
    String? priority,
    Value<String?> sampleType = const Value.absent(),
    String? status,
    Value<DateTime?> specimenCollectedAt = const Value.absent(),
    Value<DateTime?> specimenReceivedAt = const Value.absent(),
    Value<String?> orderedBy = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? version,
    bool? hasPendingChanges,
    Value<String?> patientFirstName = const Value.absent(),
    Value<String?> patientLastName = const Value.absent(),
    Value<String?> patientHospitalNo = const Value.absent(),
    Value<String?> orderedByName = const Value.absent(),
  }) => LocalLabOrder(
    id: id ?? this.id,
    localOnlyId: localOnlyId.present ? localOnlyId.value : this.localOnlyId,
    patientId: patientId ?? this.patientId,
    encounterId: encounterId.present ? encounterId.value : this.encounterId,
    panelId: panelId.present ? panelId.value : this.panelId,
    testName: testName.present ? testName.value : this.testName,
    clinicalIndication: clinicalIndication.present
        ? clinicalIndication.value
        : this.clinicalIndication,
    priority: priority ?? this.priority,
    sampleType: sampleType.present ? sampleType.value : this.sampleType,
    status: status ?? this.status,
    specimenCollectedAt: specimenCollectedAt.present
        ? specimenCollectedAt.value
        : this.specimenCollectedAt,
    specimenReceivedAt: specimenReceivedAt.present
        ? specimenReceivedAt.value
        : this.specimenReceivedAt,
    orderedBy: orderedBy.present ? orderedBy.value : this.orderedBy,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    version: version ?? this.version,
    hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
    patientFirstName: patientFirstName.present
        ? patientFirstName.value
        : this.patientFirstName,
    patientLastName: patientLastName.present
        ? patientLastName.value
        : this.patientLastName,
    patientHospitalNo: patientHospitalNo.present
        ? patientHospitalNo.value
        : this.patientHospitalNo,
    orderedByName: orderedByName.present
        ? orderedByName.value
        : this.orderedByName,
  );
  LocalLabOrder copyWithCompanion(LocalLabOrdersCompanion data) {
    return LocalLabOrder(
      id: data.id.present ? data.id.value : this.id,
      localOnlyId: data.localOnlyId.present
          ? data.localOnlyId.value
          : this.localOnlyId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      encounterId: data.encounterId.present
          ? data.encounterId.value
          : this.encounterId,
      panelId: data.panelId.present ? data.panelId.value : this.panelId,
      testName: data.testName.present ? data.testName.value : this.testName,
      clinicalIndication: data.clinicalIndication.present
          ? data.clinicalIndication.value
          : this.clinicalIndication,
      priority: data.priority.present ? data.priority.value : this.priority,
      sampleType: data.sampleType.present
          ? data.sampleType.value
          : this.sampleType,
      status: data.status.present ? data.status.value : this.status,
      specimenCollectedAt: data.specimenCollectedAt.present
          ? data.specimenCollectedAt.value
          : this.specimenCollectedAt,
      specimenReceivedAt: data.specimenReceivedAt.present
          ? data.specimenReceivedAt.value
          : this.specimenReceivedAt,
      orderedBy: data.orderedBy.present ? data.orderedBy.value : this.orderedBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      hasPendingChanges: data.hasPendingChanges.present
          ? data.hasPendingChanges.value
          : this.hasPendingChanges,
      patientFirstName: data.patientFirstName.present
          ? data.patientFirstName.value
          : this.patientFirstName,
      patientLastName: data.patientLastName.present
          ? data.patientLastName.value
          : this.patientLastName,
      patientHospitalNo: data.patientHospitalNo.present
          ? data.patientHospitalNo.value
          : this.patientHospitalNo,
      orderedByName: data.orderedByName.present
          ? data.orderedByName.value
          : this.orderedByName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalLabOrder(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterId: $encounterId, ')
          ..write('panelId: $panelId, ')
          ..write('testName: $testName, ')
          ..write('clinicalIndication: $clinicalIndication, ')
          ..write('priority: $priority, ')
          ..write('sampleType: $sampleType, ')
          ..write('status: $status, ')
          ..write('specimenCollectedAt: $specimenCollectedAt, ')
          ..write('specimenReceivedAt: $specimenReceivedAt, ')
          ..write('orderedBy: $orderedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('orderedByName: $orderedByName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    localOnlyId,
    patientId,
    encounterId,
    panelId,
    testName,
    clinicalIndication,
    priority,
    sampleType,
    status,
    specimenCollectedAt,
    specimenReceivedAt,
    orderedBy,
    createdAt,
    updatedAt,
    version,
    hasPendingChanges,
    patientFirstName,
    patientLastName,
    patientHospitalNo,
    orderedByName,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalLabOrder &&
          other.id == this.id &&
          other.localOnlyId == this.localOnlyId &&
          other.patientId == this.patientId &&
          other.encounterId == this.encounterId &&
          other.panelId == this.panelId &&
          other.testName == this.testName &&
          other.clinicalIndication == this.clinicalIndication &&
          other.priority == this.priority &&
          other.sampleType == this.sampleType &&
          other.status == this.status &&
          other.specimenCollectedAt == this.specimenCollectedAt &&
          other.specimenReceivedAt == this.specimenReceivedAt &&
          other.orderedBy == this.orderedBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.hasPendingChanges == this.hasPendingChanges &&
          other.patientFirstName == this.patientFirstName &&
          other.patientLastName == this.patientLastName &&
          other.patientHospitalNo == this.patientHospitalNo &&
          other.orderedByName == this.orderedByName);
}

class LocalLabOrdersCompanion extends UpdateCompanion<LocalLabOrder> {
  final Value<String> id;
  final Value<String?> localOnlyId;
  final Value<String> patientId;
  final Value<String?> encounterId;
  final Value<String?> panelId;
  final Value<String?> testName;
  final Value<String?> clinicalIndication;
  final Value<String> priority;
  final Value<String?> sampleType;
  final Value<String> status;
  final Value<DateTime?> specimenCollectedAt;
  final Value<DateTime?> specimenReceivedAt;
  final Value<String?> orderedBy;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> version;
  final Value<bool> hasPendingChanges;
  final Value<String?> patientFirstName;
  final Value<String?> patientLastName;
  final Value<String?> patientHospitalNo;
  final Value<String?> orderedByName;
  final Value<int> rowid;
  const LocalLabOrdersCompanion({
    this.id = const Value.absent(),
    this.localOnlyId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.encounterId = const Value.absent(),
    this.panelId = const Value.absent(),
    this.testName = const Value.absent(),
    this.clinicalIndication = const Value.absent(),
    this.priority = const Value.absent(),
    this.sampleType = const Value.absent(),
    this.status = const Value.absent(),
    this.specimenCollectedAt = const Value.absent(),
    this.specimenReceivedAt = const Value.absent(),
    this.orderedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.orderedByName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalLabOrdersCompanion.insert({
    required String id,
    this.localOnlyId = const Value.absent(),
    required String patientId,
    this.encounterId = const Value.absent(),
    this.panelId = const Value.absent(),
    this.testName = const Value.absent(),
    this.clinicalIndication = const Value.absent(),
    this.priority = const Value.absent(),
    this.sampleType = const Value.absent(),
    this.status = const Value.absent(),
    this.specimenCollectedAt = const Value.absent(),
    this.specimenReceivedAt = const Value.absent(),
    this.orderedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.hasPendingChanges = const Value.absent(),
    this.patientFirstName = const Value.absent(),
    this.patientLastName = const Value.absent(),
    this.patientHospitalNo = const Value.absent(),
    this.orderedByName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId);
  static Insertable<LocalLabOrder> custom({
    Expression<String>? id,
    Expression<String>? localOnlyId,
    Expression<String>? patientId,
    Expression<String>? encounterId,
    Expression<String>? panelId,
    Expression<String>? testName,
    Expression<String>? clinicalIndication,
    Expression<String>? priority,
    Expression<String>? sampleType,
    Expression<String>? status,
    Expression<DateTime>? specimenCollectedAt,
    Expression<DateTime>? specimenReceivedAt,
    Expression<String>? orderedBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? hasPendingChanges,
    Expression<String>? patientFirstName,
    Expression<String>? patientLastName,
    Expression<String>? patientHospitalNo,
    Expression<String>? orderedByName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localOnlyId != null) 'local_only_id': localOnlyId,
      if (patientId != null) 'patient_id': patientId,
      if (encounterId != null) 'encounter_id': encounterId,
      if (panelId != null) 'panel_id': panelId,
      if (testName != null) 'test_name': testName,
      if (clinicalIndication != null) 'clinical_indication': clinicalIndication,
      if (priority != null) 'priority': priority,
      if (sampleType != null) 'sample_type': sampleType,
      if (status != null) 'status': status,
      if (specimenCollectedAt != null)
        'specimen_collected_at': specimenCollectedAt,
      if (specimenReceivedAt != null)
        'specimen_received_at': specimenReceivedAt,
      if (orderedBy != null) 'ordered_by': orderedBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (hasPendingChanges != null) 'has_pending_changes': hasPendingChanges,
      if (patientFirstName != null) 'patient_first_name': patientFirstName,
      if (patientLastName != null) 'patient_last_name': patientLastName,
      if (patientHospitalNo != null) 'patient_hospital_no': patientHospitalNo,
      if (orderedByName != null) 'ordered_by_name': orderedByName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalLabOrdersCompanion copyWith({
    Value<String>? id,
    Value<String?>? localOnlyId,
    Value<String>? patientId,
    Value<String?>? encounterId,
    Value<String?>? panelId,
    Value<String?>? testName,
    Value<String?>? clinicalIndication,
    Value<String>? priority,
    Value<String?>? sampleType,
    Value<String>? status,
    Value<DateTime?>? specimenCollectedAt,
    Value<DateTime?>? specimenReceivedAt,
    Value<String?>? orderedBy,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? version,
    Value<bool>? hasPendingChanges,
    Value<String?>? patientFirstName,
    Value<String?>? patientLastName,
    Value<String?>? patientHospitalNo,
    Value<String?>? orderedByName,
    Value<int>? rowid,
  }) {
    return LocalLabOrdersCompanion(
      id: id ?? this.id,
      localOnlyId: localOnlyId ?? this.localOnlyId,
      patientId: patientId ?? this.patientId,
      encounterId: encounterId ?? this.encounterId,
      panelId: panelId ?? this.panelId,
      testName: testName ?? this.testName,
      clinicalIndication: clinicalIndication ?? this.clinicalIndication,
      priority: priority ?? this.priority,
      sampleType: sampleType ?? this.sampleType,
      status: status ?? this.status,
      specimenCollectedAt: specimenCollectedAt ?? this.specimenCollectedAt,
      specimenReceivedAt: specimenReceivedAt ?? this.specimenReceivedAt,
      orderedBy: orderedBy ?? this.orderedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      patientFirstName: patientFirstName ?? this.patientFirstName,
      patientLastName: patientLastName ?? this.patientLastName,
      patientHospitalNo: patientHospitalNo ?? this.patientHospitalNo,
      orderedByName: orderedByName ?? this.orderedByName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (localOnlyId.present) {
      map['local_only_id'] = Variable<String>(localOnlyId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (encounterId.present) {
      map['encounter_id'] = Variable<String>(encounterId.value);
    }
    if (panelId.present) {
      map['panel_id'] = Variable<String>(panelId.value);
    }
    if (testName.present) {
      map['test_name'] = Variable<String>(testName.value);
    }
    if (clinicalIndication.present) {
      map['clinical_indication'] = Variable<String>(clinicalIndication.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (sampleType.present) {
      map['sample_type'] = Variable<String>(sampleType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (specimenCollectedAt.present) {
      map['specimen_collected_at'] = Variable<DateTime>(
        specimenCollectedAt.value,
      );
    }
    if (specimenReceivedAt.present) {
      map['specimen_received_at'] = Variable<DateTime>(
        specimenReceivedAt.value,
      );
    }
    if (orderedBy.present) {
      map['ordered_by'] = Variable<String>(orderedBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (hasPendingChanges.present) {
      map['has_pending_changes'] = Variable<bool>(hasPendingChanges.value);
    }
    if (patientFirstName.present) {
      map['patient_first_name'] = Variable<String>(patientFirstName.value);
    }
    if (patientLastName.present) {
      map['patient_last_name'] = Variable<String>(patientLastName.value);
    }
    if (patientHospitalNo.present) {
      map['patient_hospital_no'] = Variable<String>(patientHospitalNo.value);
    }
    if (orderedByName.present) {
      map['ordered_by_name'] = Variable<String>(orderedByName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalLabOrdersCompanion(')
          ..write('id: $id, ')
          ..write('localOnlyId: $localOnlyId, ')
          ..write('patientId: $patientId, ')
          ..write('encounterId: $encounterId, ')
          ..write('panelId: $panelId, ')
          ..write('testName: $testName, ')
          ..write('clinicalIndication: $clinicalIndication, ')
          ..write('priority: $priority, ')
          ..write('sampleType: $sampleType, ')
          ..write('status: $status, ')
          ..write('specimenCollectedAt: $specimenCollectedAt, ')
          ..write('specimenReceivedAt: $specimenReceivedAt, ')
          ..write('orderedBy: $orderedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('hasPendingChanges: $hasPendingChanges, ')
          ..write('patientFirstName: $patientFirstName, ')
          ..write('patientLastName: $patientLastName, ')
          ..write('patientHospitalNo: $patientHospitalNo, ')
          ..write('orderedByName: $orderedByName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalPatientsTable localPatients = $LocalPatientsTable(this);
  late final $PendingMutationsTable pendingMutations = $PendingMutationsTable(
    this,
  );
  late final $LocalQueueEntriesTable localQueueEntries =
      $LocalQueueEntriesTable(this);
  late final $LocalAppointmentsTable localAppointments =
      $LocalAppointmentsTable(this);
  late final $LocalAdmissionsTable localAdmissions = $LocalAdmissionsTable(
    this,
  );
  late final $LocalEmergencyRegistrationsTable localEmergencyRegistrations =
      $LocalEmergencyRegistrationsTable(this);
  late final $LocalIcuAdmissionsTable localIcuAdmissions =
      $LocalIcuAdmissionsTable(this);
  late final $LocalIcuObservationsTable localIcuObservations =
      $LocalIcuObservationsTable(this);
  late final $LocalInfusionsTable localInfusions = $LocalInfusionsTable(this);
  late final $LocalEncountersTable localEncounters = $LocalEncountersTable(
    this,
  );
  late final $LocalVitalsTable localVitals = $LocalVitalsTable(this);
  late final $LocalLabOrdersTable localLabOrders = $LocalLabOrdersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localPatients,
    pendingMutations,
    localQueueEntries,
    localAppointments,
    localAdmissions,
    localEmergencyRegistrations,
    localIcuAdmissions,
    localIcuObservations,
    localInfusions,
    localEncounters,
    localVitals,
    localLabOrders,
  ];
}

typedef $$LocalPatientsTableCreateCompanionBuilder =
    LocalPatientsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      Value<String?> hospitalNo,
      required String firstName,
      Value<String?> middleName,
      required String lastName,
      Value<String?> nationalIdEncrypted,
      Value<String?> phone,
      Value<String?> phoneAlt,
      Value<String?> email,
      Value<String?> address,
      Value<String?> village,
      Value<String?> district,
      Value<String?> region,
      Value<String?> country,
      Value<String?> sex,
      Value<String?> genderIdentity,
      Value<String?> category,
      Value<String?> dateOfBirth,
      Value<int?> ageYears,
      Value<String?> imageUrl,
      Value<String?> nokName,
      Value<String?> nokPhone,
      Value<String?> nokRelationship,
      Value<String?> nokAddress,
      Value<bool> isDeceased,
      Value<String?> dateOfDeath,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<int> rowid,
    });
typedef $$LocalPatientsTableUpdateCompanionBuilder =
    LocalPatientsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String?> hospitalNo,
      Value<String> firstName,
      Value<String?> middleName,
      Value<String> lastName,
      Value<String?> nationalIdEncrypted,
      Value<String?> phone,
      Value<String?> phoneAlt,
      Value<String?> email,
      Value<String?> address,
      Value<String?> village,
      Value<String?> district,
      Value<String?> region,
      Value<String?> country,
      Value<String?> sex,
      Value<String?> genderIdentity,
      Value<String?> category,
      Value<String?> dateOfBirth,
      Value<int?> ageYears,
      Value<String?> imageUrl,
      Value<String?> nokName,
      Value<String?> nokPhone,
      Value<String?> nokRelationship,
      Value<String?> nokAddress,
      Value<bool> isDeceased,
      Value<String?> dateOfDeath,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<int> rowid,
    });

class $$LocalPatientsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPatientsTable> {
  $$LocalPatientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hospitalNo => $composableBuilder(
    column: $table.hospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nationalIdEncrypted => $composableBuilder(
    column: $table.nationalIdEncrypted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneAlt => $composableBuilder(
    column: $table.phoneAlt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get village => $composableBuilder(
    column: $table.village,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genderIdentity => $composableBuilder(
    column: $table.genderIdentity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ageYears => $composableBuilder(
    column: $table.ageYears,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nokName => $composableBuilder(
    column: $table.nokName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nokPhone => $composableBuilder(
    column: $table.nokPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nokRelationship => $composableBuilder(
    column: $table.nokRelationship,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nokAddress => $composableBuilder(
    column: $table.nokAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeceased => $composableBuilder(
    column: $table.isDeceased,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateOfDeath => $composableBuilder(
    column: $table.dateOfDeath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPatientsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPatientsTable> {
  $$LocalPatientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hospitalNo => $composableBuilder(
    column: $table.hospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nationalIdEncrypted => $composableBuilder(
    column: $table.nationalIdEncrypted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneAlt => $composableBuilder(
    column: $table.phoneAlt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get village => $composableBuilder(
    column: $table.village,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genderIdentity => $composableBuilder(
    column: $table.genderIdentity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ageYears => $composableBuilder(
    column: $table.ageYears,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nokName => $composableBuilder(
    column: $table.nokName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nokPhone => $composableBuilder(
    column: $table.nokPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nokRelationship => $composableBuilder(
    column: $table.nokRelationship,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nokAddress => $composableBuilder(
    column: $table.nokAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeceased => $composableBuilder(
    column: $table.isDeceased,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateOfDeath => $composableBuilder(
    column: $table.dateOfDeath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPatientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPatientsTable> {
  $$LocalPatientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hospitalNo => $composableBuilder(
    column: $table.hospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get nationalIdEncrypted => $composableBuilder(
    column: $table.nationalIdEncrypted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get phoneAlt =>
      $composableBuilder(column: $table.phoneAlt, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get village =>
      $composableBuilder(column: $table.village, builder: (column) => column);

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<String> get genderIdentity => $composableBuilder(
    column: $table.genderIdentity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ageYears =>
      $composableBuilder(column: $table.ageYears, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get nokName =>
      $composableBuilder(column: $table.nokName, builder: (column) => column);

  GeneratedColumn<String> get nokPhone =>
      $composableBuilder(column: $table.nokPhone, builder: (column) => column);

  GeneratedColumn<String> get nokRelationship => $composableBuilder(
    column: $table.nokRelationship,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nokAddress => $composableBuilder(
    column: $table.nokAddress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeceased => $composableBuilder(
    column: $table.isDeceased,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dateOfDeath => $composableBuilder(
    column: $table.dateOfDeath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );
}

class $$LocalPatientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPatientsTable,
          LocalPatient,
          $$LocalPatientsTableFilterComposer,
          $$LocalPatientsTableOrderingComposer,
          $$LocalPatientsTableAnnotationComposer,
          $$LocalPatientsTableCreateCompanionBuilder,
          $$LocalPatientsTableUpdateCompanionBuilder,
          (
            LocalPatient,
            BaseReferences<_$AppDatabase, $LocalPatientsTable, LocalPatient>,
          ),
          LocalPatient,
          PrefetchHooks Function()
        > {
  $$LocalPatientsTableTableManager(_$AppDatabase db, $LocalPatientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPatientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPatientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPatientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> hospitalNo = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String?> middleName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String?> nationalIdEncrypted = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> phoneAlt = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> village = const Value.absent(),
                Value<String?> district = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<String?> genderIdentity = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> dateOfBirth = const Value.absent(),
                Value<int?> ageYears = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> nokName = const Value.absent(),
                Value<String?> nokPhone = const Value.absent(),
                Value<String?> nokRelationship = const Value.absent(),
                Value<String?> nokAddress = const Value.absent(),
                Value<bool> isDeceased = const Value.absent(),
                Value<String?> dateOfDeath = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPatientsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                hospitalNo: hospitalNo,
                firstName: firstName,
                middleName: middleName,
                lastName: lastName,
                nationalIdEncrypted: nationalIdEncrypted,
                phone: phone,
                phoneAlt: phoneAlt,
                email: email,
                address: address,
                village: village,
                district: district,
                region: region,
                country: country,
                sex: sex,
                genderIdentity: genderIdentity,
                category: category,
                dateOfBirth: dateOfBirth,
                ageYears: ageYears,
                imageUrl: imageUrl,
                nokName: nokName,
                nokPhone: nokPhone,
                nokRelationship: nokRelationship,
                nokAddress: nokAddress,
                isDeceased: isDeceased,
                dateOfDeath: dateOfDeath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> hospitalNo = const Value.absent(),
                required String firstName,
                Value<String?> middleName = const Value.absent(),
                required String lastName,
                Value<String?> nationalIdEncrypted = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> phoneAlt = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> village = const Value.absent(),
                Value<String?> district = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<String?> genderIdentity = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> dateOfBirth = const Value.absent(),
                Value<int?> ageYears = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> nokName = const Value.absent(),
                Value<String?> nokPhone = const Value.absent(),
                Value<String?> nokRelationship = const Value.absent(),
                Value<String?> nokAddress = const Value.absent(),
                Value<bool> isDeceased = const Value.absent(),
                Value<String?> dateOfDeath = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPatientsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                hospitalNo: hospitalNo,
                firstName: firstName,
                middleName: middleName,
                lastName: lastName,
                nationalIdEncrypted: nationalIdEncrypted,
                phone: phone,
                phoneAlt: phoneAlt,
                email: email,
                address: address,
                village: village,
                district: district,
                region: region,
                country: country,
                sex: sex,
                genderIdentity: genderIdentity,
                category: category,
                dateOfBirth: dateOfBirth,
                ageYears: ageYears,
                imageUrl: imageUrl,
                nokName: nokName,
                nokPhone: nokPhone,
                nokRelationship: nokRelationship,
                nokAddress: nokAddress,
                isDeceased: isDeceased,
                dateOfDeath: dateOfDeath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPatientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPatientsTable,
      LocalPatient,
      $$LocalPatientsTableFilterComposer,
      $$LocalPatientsTableOrderingComposer,
      $$LocalPatientsTableAnnotationComposer,
      $$LocalPatientsTableCreateCompanionBuilder,
      $$LocalPatientsTableUpdateCompanionBuilder,
      (
        LocalPatient,
        BaseReferences<_$AppDatabase, $LocalPatientsTable, LocalPatient>,
      ),
      LocalPatient,
      PrefetchHooks Function()
    >;
typedef $$PendingMutationsTableCreateCompanionBuilder =
    PendingMutationsCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String operation,
      required String payloadJson,
      Value<int?> baseVersion,
      required DateTime createdAt,
      Value<String?> createdBy,
      Value<String> status,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<String?> conflictServerStateJson,
      Value<int> rowid,
    });
typedef $$PendingMutationsTableUpdateCompanionBuilder =
    PendingMutationsCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operation,
      Value<String> payloadJson,
      Value<int?> baseVersion,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String> status,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<String?> conflictServerStateJson,
      Value<int> rowid,
    });

class $$PendingMutationsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingMutationsTable> {
  $$PendingMutationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictServerStateJson => $composableBuilder(
    column: $table.conflictServerStateJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingMutationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingMutationsTable> {
  $$PendingMutationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictServerStateJson => $composableBuilder(
    column: $table.conflictServerStateJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingMutationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingMutationsTable> {
  $$PendingMutationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get conflictServerStateJson => $composableBuilder(
    column: $table.conflictServerStateJson,
    builder: (column) => column,
  );
}

class $$PendingMutationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingMutationsTable,
          PendingMutation,
          $$PendingMutationsTableFilterComposer,
          $$PendingMutationsTableOrderingComposer,
          $$PendingMutationsTableAnnotationComposer,
          $$PendingMutationsTableCreateCompanionBuilder,
          $$PendingMutationsTableUpdateCompanionBuilder,
          (
            PendingMutation,
            BaseReferences<
              _$AppDatabase,
              $PendingMutationsTable,
              PendingMutation
            >,
          ),
          PendingMutation,
          PrefetchHooks Function()
        > {
  $$PendingMutationsTableTableManager(
    _$AppDatabase db,
    $PendingMutationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingMutationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingMutationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingMutationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int?> baseVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> conflictServerStateJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingMutationsCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payloadJson: payloadJson,
                baseVersion: baseVersion,
                createdAt: createdAt,
                createdBy: createdBy,
                status: status,
                retryCount: retryCount,
                lastError: lastError,
                conflictServerStateJson: conflictServerStateJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String operation,
                required String payloadJson,
                Value<int?> baseVersion = const Value.absent(),
                required DateTime createdAt,
                Value<String?> createdBy = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> conflictServerStateJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingMutationsCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payloadJson: payloadJson,
                baseVersion: baseVersion,
                createdAt: createdAt,
                createdBy: createdBy,
                status: status,
                retryCount: retryCount,
                lastError: lastError,
                conflictServerStateJson: conflictServerStateJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingMutationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingMutationsTable,
      PendingMutation,
      $$PendingMutationsTableFilterComposer,
      $$PendingMutationsTableOrderingComposer,
      $$PendingMutationsTableAnnotationComposer,
      $$PendingMutationsTableCreateCompanionBuilder,
      $$PendingMutationsTableUpdateCompanionBuilder,
      (
        PendingMutation,
        BaseReferences<_$AppDatabase, $PendingMutationsTable, PendingMutation>,
      ),
      PendingMutation,
      PrefetchHooks Function()
    >;
typedef $$LocalQueueEntriesTableCreateCompanionBuilder =
    LocalQueueEntriesCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      Value<String?> appointmentId,
      Value<String?> patientId,
      Value<String?> departmentId,
      Value<String> status,
      Value<String?> notes,
      Value<DateTime?> checkInTime,
      Value<DateTime?> calledAt,
      Value<DateTime?> consultationStart,
      Value<DateTime?> consultationEnd,
      Value<int> queuePosition,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> appointmentReason,
      Value<String?> appointmentType,
      Value<int> rowid,
    });
typedef $$LocalQueueEntriesTableUpdateCompanionBuilder =
    LocalQueueEntriesCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String?> appointmentId,
      Value<String?> patientId,
      Value<String?> departmentId,
      Value<String> status,
      Value<String?> notes,
      Value<DateTime?> checkInTime,
      Value<DateTime?> calledAt,
      Value<DateTime?> consultationStart,
      Value<DateTime?> consultationEnd,
      Value<int> queuePosition,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> appointmentReason,
      Value<String?> appointmentType,
      Value<int> rowid,
    });

class $$LocalQueueEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalQueueEntriesTable> {
  $$LocalQueueEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appointmentId => $composableBuilder(
    column: $table.appointmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInTime => $composableBuilder(
    column: $table.checkInTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get calledAt => $composableBuilder(
    column: $table.calledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get consultationStart => $composableBuilder(
    column: $table.consultationStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get consultationEnd => $composableBuilder(
    column: $table.consultationEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appointmentReason => $composableBuilder(
    column: $table.appointmentReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appointmentType => $composableBuilder(
    column: $table.appointmentType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalQueueEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalQueueEntriesTable> {
  $$LocalQueueEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appointmentId => $composableBuilder(
    column: $table.appointmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInTime => $composableBuilder(
    column: $table.checkInTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get calledAt => $composableBuilder(
    column: $table.calledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consultationStart => $composableBuilder(
    column: $table.consultationStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consultationEnd => $composableBuilder(
    column: $table.consultationEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appointmentReason => $composableBuilder(
    column: $table.appointmentReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appointmentType => $composableBuilder(
    column: $table.appointmentType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalQueueEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalQueueEntriesTable> {
  $$LocalQueueEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appointmentId => $composableBuilder(
    column: $table.appointmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get checkInTime => $composableBuilder(
    column: $table.checkInTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get calledAt =>
      $composableBuilder(column: $table.calledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get consultationStart => $composableBuilder(
    column: $table.consultationStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get consultationEnd => $composableBuilder(
    column: $table.consultationEnd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appointmentReason => $composableBuilder(
    column: $table.appointmentReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appointmentType => $composableBuilder(
    column: $table.appointmentType,
    builder: (column) => column,
  );
}

class $$LocalQueueEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalQueueEntriesTable,
          LocalQueueEntry,
          $$LocalQueueEntriesTableFilterComposer,
          $$LocalQueueEntriesTableOrderingComposer,
          $$LocalQueueEntriesTableAnnotationComposer,
          $$LocalQueueEntriesTableCreateCompanionBuilder,
          $$LocalQueueEntriesTableUpdateCompanionBuilder,
          (
            LocalQueueEntry,
            BaseReferences<
              _$AppDatabase,
              $LocalQueueEntriesTable,
              LocalQueueEntry
            >,
          ),
          LocalQueueEntry,
          PrefetchHooks Function()
        > {
  $$LocalQueueEntriesTableTableManager(
    _$AppDatabase db,
    $LocalQueueEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalQueueEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalQueueEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalQueueEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> appointmentId = const Value.absent(),
                Value<String?> patientId = const Value.absent(),
                Value<String?> departmentId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> checkInTime = const Value.absent(),
                Value<DateTime?> calledAt = const Value.absent(),
                Value<DateTime?> consultationStart = const Value.absent(),
                Value<DateTime?> consultationEnd = const Value.absent(),
                Value<int> queuePosition = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> appointmentReason = const Value.absent(),
                Value<String?> appointmentType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalQueueEntriesCompanion(
                id: id,
                localOnlyId: localOnlyId,
                appointmentId: appointmentId,
                patientId: patientId,
                departmentId: departmentId,
                status: status,
                notes: notes,
                checkInTime: checkInTime,
                calledAt: calledAt,
                consultationStart: consultationStart,
                consultationEnd: consultationEnd,
                queuePosition: queuePosition,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                appointmentReason: appointmentReason,
                appointmentType: appointmentType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> appointmentId = const Value.absent(),
                Value<String?> patientId = const Value.absent(),
                Value<String?> departmentId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> checkInTime = const Value.absent(),
                Value<DateTime?> calledAt = const Value.absent(),
                Value<DateTime?> consultationStart = const Value.absent(),
                Value<DateTime?> consultationEnd = const Value.absent(),
                Value<int> queuePosition = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> appointmentReason = const Value.absent(),
                Value<String?> appointmentType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalQueueEntriesCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                appointmentId: appointmentId,
                patientId: patientId,
                departmentId: departmentId,
                status: status,
                notes: notes,
                checkInTime: checkInTime,
                calledAt: calledAt,
                consultationStart: consultationStart,
                consultationEnd: consultationEnd,
                queuePosition: queuePosition,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                appointmentReason: appointmentReason,
                appointmentType: appointmentType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalQueueEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalQueueEntriesTable,
      LocalQueueEntry,
      $$LocalQueueEntriesTableFilterComposer,
      $$LocalQueueEntriesTableOrderingComposer,
      $$LocalQueueEntriesTableAnnotationComposer,
      $$LocalQueueEntriesTableCreateCompanionBuilder,
      $$LocalQueueEntriesTableUpdateCompanionBuilder,
      (
        LocalQueueEntry,
        BaseReferences<_$AppDatabase, $LocalQueueEntriesTable, LocalQueueEntry>,
      ),
      LocalQueueEntry,
      PrefetchHooks Function()
    >;
typedef $$LocalAppointmentsTableCreateCompanionBuilder =
    LocalAppointmentsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      required String patientId,
      Value<String?> departmentId,
      Value<String?> providerId,
      Value<DateTime?> scheduledAt,
      Value<String?> reason,
      Value<String> appointmentType,
      Value<String> status,
      Value<DateTime?> checkedInAt,
      Value<String?> cancellationReason,
      Value<DateTime?> cancelledAt,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> providerFullName,
      Value<String?> departmentName,
      Value<int> rowid,
    });
typedef $$LocalAppointmentsTableUpdateCompanionBuilder =
    LocalAppointmentsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String> patientId,
      Value<String?> departmentId,
      Value<String?> providerId,
      Value<DateTime?> scheduledAt,
      Value<String?> reason,
      Value<String> appointmentType,
      Value<String> status,
      Value<DateTime?> checkedInAt,
      Value<String?> cancellationReason,
      Value<DateTime?> cancelledAt,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> providerFullName,
      Value<String?> departmentName,
      Value<int> rowid,
    });

class $$LocalAppointmentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAppointmentsTable> {
  $$LocalAppointmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appointmentType => $composableBuilder(
    column: $table.appointmentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedInAt => $composableBuilder(
    column: $table.checkedInAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerFullName => $composableBuilder(
    column: $table.providerFullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departmentName => $composableBuilder(
    column: $table.departmentName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalAppointmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAppointmentsTable> {
  $$LocalAppointmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appointmentType => $composableBuilder(
    column: $table.appointmentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedInAt => $composableBuilder(
    column: $table.checkedInAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerFullName => $composableBuilder(
    column: $table.providerFullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departmentName => $composableBuilder(
    column: $table.departmentName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalAppointmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAppointmentsTable> {
  $$LocalAppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get appointmentType => $composableBuilder(
    column: $table.appointmentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedInAt => $composableBuilder(
    column: $table.checkedInAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerFullName => $composableBuilder(
    column: $table.providerFullName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get departmentName => $composableBuilder(
    column: $table.departmentName,
    builder: (column) => column,
  );
}

class $$LocalAppointmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAppointmentsTable,
          LocalAppointment,
          $$LocalAppointmentsTableFilterComposer,
          $$LocalAppointmentsTableOrderingComposer,
          $$LocalAppointmentsTableAnnotationComposer,
          $$LocalAppointmentsTableCreateCompanionBuilder,
          $$LocalAppointmentsTableUpdateCompanionBuilder,
          (
            LocalAppointment,
            BaseReferences<
              _$AppDatabase,
              $LocalAppointmentsTable,
              LocalAppointment
            >,
          ),
          LocalAppointment,
          PrefetchHooks Function()
        > {
  $$LocalAppointmentsTableTableManager(
    _$AppDatabase db,
    $LocalAppointmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAppointmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String?> departmentId = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                Value<DateTime?> scheduledAt = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> appointmentType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> checkedInAt = const Value.absent(),
                Value<String?> cancellationReason = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> providerFullName = const Value.absent(),
                Value<String?> departmentName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAppointmentsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                departmentId: departmentId,
                providerId: providerId,
                scheduledAt: scheduledAt,
                reason: reason,
                appointmentType: appointmentType,
                status: status,
                checkedInAt: checkedInAt,
                cancellationReason: cancellationReason,
                cancelledAt: cancelledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                providerFullName: providerFullName,
                departmentName: departmentName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                required String patientId,
                Value<String?> departmentId = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                Value<DateTime?> scheduledAt = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> appointmentType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> checkedInAt = const Value.absent(),
                Value<String?> cancellationReason = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> providerFullName = const Value.absent(),
                Value<String?> departmentName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAppointmentsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                departmentId: departmentId,
                providerId: providerId,
                scheduledAt: scheduledAt,
                reason: reason,
                appointmentType: appointmentType,
                status: status,
                checkedInAt: checkedInAt,
                cancellationReason: cancellationReason,
                cancelledAt: cancelledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                providerFullName: providerFullName,
                departmentName: departmentName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalAppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAppointmentsTable,
      LocalAppointment,
      $$LocalAppointmentsTableFilterComposer,
      $$LocalAppointmentsTableOrderingComposer,
      $$LocalAppointmentsTableAnnotationComposer,
      $$LocalAppointmentsTableCreateCompanionBuilder,
      $$LocalAppointmentsTableUpdateCompanionBuilder,
      (
        LocalAppointment,
        BaseReferences<
          _$AppDatabase,
          $LocalAppointmentsTable,
          LocalAppointment
        >,
      ),
      LocalAppointment,
      PrefetchHooks Function()
    >;
typedef $$LocalAdmissionsTableCreateCompanionBuilder =
    LocalAdmissionsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      required String patientId,
      Value<String?> encounterId,
      Value<String?> wardId,
      Value<String?> bedId,
      Value<String> admissionType,
      Value<String?> admissionDiagnosis,
      Value<String?> admittingClinicianId,
      Value<DateTime?> expectedDischargeDate,
      Value<DateTime?> actualDischargeDate,
      Value<String> status,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> wardName,
      Value<String?> bedNumber,
      Value<int> rowid,
    });
typedef $$LocalAdmissionsTableUpdateCompanionBuilder =
    LocalAdmissionsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String> patientId,
      Value<String?> encounterId,
      Value<String?> wardId,
      Value<String?> bedId,
      Value<String> admissionType,
      Value<String?> admissionDiagnosis,
      Value<String?> admittingClinicianId,
      Value<DateTime?> expectedDischargeDate,
      Value<DateTime?> actualDischargeDate,
      Value<String> status,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> wardName,
      Value<String?> bedNumber,
      Value<int> rowid,
    });

class $$LocalAdmissionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAdmissionsTable> {
  $$LocalAdmissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wardId => $composableBuilder(
    column: $table.wardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bedId => $composableBuilder(
    column: $table.bedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admissionType => $composableBuilder(
    column: $table.admissionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admissionDiagnosis => $composableBuilder(
    column: $table.admissionDiagnosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admittingClinicianId => $composableBuilder(
    column: $table.admittingClinicianId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expectedDischargeDate => $composableBuilder(
    column: $table.expectedDischargeDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualDischargeDate => $composableBuilder(
    column: $table.actualDischargeDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wardName => $composableBuilder(
    column: $table.wardName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bedNumber => $composableBuilder(
    column: $table.bedNumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalAdmissionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAdmissionsTable> {
  $$LocalAdmissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wardId => $composableBuilder(
    column: $table.wardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bedId => $composableBuilder(
    column: $table.bedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admissionType => $composableBuilder(
    column: $table.admissionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admissionDiagnosis => $composableBuilder(
    column: $table.admissionDiagnosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admittingClinicianId => $composableBuilder(
    column: $table.admittingClinicianId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expectedDischargeDate => $composableBuilder(
    column: $table.expectedDischargeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualDischargeDate => $composableBuilder(
    column: $table.actualDischargeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wardName => $composableBuilder(
    column: $table.wardName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bedNumber => $composableBuilder(
    column: $table.bedNumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalAdmissionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAdmissionsTable> {
  $$LocalAdmissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wardId =>
      $composableBuilder(column: $table.wardId, builder: (column) => column);

  GeneratedColumn<String> get bedId =>
      $composableBuilder(column: $table.bedId, builder: (column) => column);

  GeneratedColumn<String> get admissionType => $composableBuilder(
    column: $table.admissionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get admissionDiagnosis => $composableBuilder(
    column: $table.admissionDiagnosis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get admittingClinicianId => $composableBuilder(
    column: $table.admittingClinicianId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expectedDischargeDate => $composableBuilder(
    column: $table.expectedDischargeDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get actualDischargeDate => $composableBuilder(
    column: $table.actualDischargeDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wardName =>
      $composableBuilder(column: $table.wardName, builder: (column) => column);

  GeneratedColumn<String> get bedNumber =>
      $composableBuilder(column: $table.bedNumber, builder: (column) => column);
}

class $$LocalAdmissionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAdmissionsTable,
          LocalAdmission,
          $$LocalAdmissionsTableFilterComposer,
          $$LocalAdmissionsTableOrderingComposer,
          $$LocalAdmissionsTableAnnotationComposer,
          $$LocalAdmissionsTableCreateCompanionBuilder,
          $$LocalAdmissionsTableUpdateCompanionBuilder,
          (
            LocalAdmission,
            BaseReferences<
              _$AppDatabase,
              $LocalAdmissionsTable,
              LocalAdmission
            >,
          ),
          LocalAdmission,
          PrefetchHooks Function()
        > {
  $$LocalAdmissionsTableTableManager(
    _$AppDatabase db,
    $LocalAdmissionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAdmissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAdmissionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAdmissionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String?> encounterId = const Value.absent(),
                Value<String?> wardId = const Value.absent(),
                Value<String?> bedId = const Value.absent(),
                Value<String> admissionType = const Value.absent(),
                Value<String?> admissionDiagnosis = const Value.absent(),
                Value<String?> admittingClinicianId = const Value.absent(),
                Value<DateTime?> expectedDischargeDate = const Value.absent(),
                Value<DateTime?> actualDischargeDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> wardName = const Value.absent(),
                Value<String?> bedNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAdmissionsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterId: encounterId,
                wardId: wardId,
                bedId: bedId,
                admissionType: admissionType,
                admissionDiagnosis: admissionDiagnosis,
                admittingClinicianId: admittingClinicianId,
                expectedDischargeDate: expectedDischargeDate,
                actualDischargeDate: actualDischargeDate,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                wardName: wardName,
                bedNumber: bedNumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                required String patientId,
                Value<String?> encounterId = const Value.absent(),
                Value<String?> wardId = const Value.absent(),
                Value<String?> bedId = const Value.absent(),
                Value<String> admissionType = const Value.absent(),
                Value<String?> admissionDiagnosis = const Value.absent(),
                Value<String?> admittingClinicianId = const Value.absent(),
                Value<DateTime?> expectedDischargeDate = const Value.absent(),
                Value<DateTime?> actualDischargeDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> wardName = const Value.absent(),
                Value<String?> bedNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAdmissionsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterId: encounterId,
                wardId: wardId,
                bedId: bedId,
                admissionType: admissionType,
                admissionDiagnosis: admissionDiagnosis,
                admittingClinicianId: admittingClinicianId,
                expectedDischargeDate: expectedDischargeDate,
                actualDischargeDate: actualDischargeDate,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                wardName: wardName,
                bedNumber: bedNumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalAdmissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAdmissionsTable,
      LocalAdmission,
      $$LocalAdmissionsTableFilterComposer,
      $$LocalAdmissionsTableOrderingComposer,
      $$LocalAdmissionsTableAnnotationComposer,
      $$LocalAdmissionsTableCreateCompanionBuilder,
      $$LocalAdmissionsTableUpdateCompanionBuilder,
      (
        LocalAdmission,
        BaseReferences<_$AppDatabase, $LocalAdmissionsTable, LocalAdmission>,
      ),
      LocalAdmission,
      PrefetchHooks Function()
    >;
typedef $$LocalEmergencyRegistrationsTableCreateCompanionBuilder =
    LocalEmergencyRegistrationsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      Value<String?> patientId,
      Value<bool> isUnidentified,
      Value<String?> tempName,
      Value<DateTime?> arrivalTime,
      Value<String?> arrivalMode,
      required String presentingEmergency,
      Value<String> triageCategory,
      Value<DateTime?> triageTime,
      Value<int?> systolicBP,
      Value<int?> diastolicBP,
      Value<int?> heartRate,
      Value<int?> respiratoryRate,
      Value<double?> temperature,
      Value<double?> spO2,
      Value<String?> consciousnessLevel,
      Value<int?> painScore,
      Value<String?> outcome,
      Value<DateTime?> outcomeTime,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> triagedByName,
      Value<String?> triagedByEmployeeNo,
      Value<int> rowid,
    });
typedef $$LocalEmergencyRegistrationsTableUpdateCompanionBuilder =
    LocalEmergencyRegistrationsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String?> patientId,
      Value<bool> isUnidentified,
      Value<String?> tempName,
      Value<DateTime?> arrivalTime,
      Value<String?> arrivalMode,
      Value<String> presentingEmergency,
      Value<String> triageCategory,
      Value<DateTime?> triageTime,
      Value<int?> systolicBP,
      Value<int?> diastolicBP,
      Value<int?> heartRate,
      Value<int?> respiratoryRate,
      Value<double?> temperature,
      Value<double?> spO2,
      Value<String?> consciousnessLevel,
      Value<int?> painScore,
      Value<String?> outcome,
      Value<DateTime?> outcomeTime,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> triagedByName,
      Value<String?> triagedByEmployeeNo,
      Value<int> rowid,
    });

class $$LocalEmergencyRegistrationsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalEmergencyRegistrationsTable> {
  $$LocalEmergencyRegistrationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUnidentified => $composableBuilder(
    column: $table.isUnidentified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tempName => $composableBuilder(
    column: $table.tempName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arrivalMode => $composableBuilder(
    column: $table.arrivalMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentingEmergency => $composableBuilder(
    column: $table.presentingEmergency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triageCategory => $composableBuilder(
    column: $table.triageCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get triageTime => $composableBuilder(
    column: $table.triageTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get systolicBP => $composableBuilder(
    column: $table.systolicBP,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diastolicBP => $composableBuilder(
    column: $table.diastolicBP,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get spO2 => $composableBuilder(
    column: $table.spO2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consciousnessLevel => $composableBuilder(
    column: $table.consciousnessLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get painScore => $composableBuilder(
    column: $table.painScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get outcomeTime => $composableBuilder(
    column: $table.outcomeTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triagedByName => $composableBuilder(
    column: $table.triagedByName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triagedByEmployeeNo => $composableBuilder(
    column: $table.triagedByEmployeeNo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalEmergencyRegistrationsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalEmergencyRegistrationsTable> {
  $$LocalEmergencyRegistrationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUnidentified => $composableBuilder(
    column: $table.isUnidentified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tempName => $composableBuilder(
    column: $table.tempName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arrivalMode => $composableBuilder(
    column: $table.arrivalMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentingEmergency => $composableBuilder(
    column: $table.presentingEmergency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triageCategory => $composableBuilder(
    column: $table.triageCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get triageTime => $composableBuilder(
    column: $table.triageTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get systolicBP => $composableBuilder(
    column: $table.systolicBP,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diastolicBP => $composableBuilder(
    column: $table.diastolicBP,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get spO2 => $composableBuilder(
    column: $table.spO2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consciousnessLevel => $composableBuilder(
    column: $table.consciousnessLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get painScore => $composableBuilder(
    column: $table.painScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get outcomeTime => $composableBuilder(
    column: $table.outcomeTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triagedByName => $composableBuilder(
    column: $table.triagedByName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triagedByEmployeeNo => $composableBuilder(
    column: $table.triagedByEmployeeNo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalEmergencyRegistrationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalEmergencyRegistrationsTable> {
  $$LocalEmergencyRegistrationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<bool> get isUnidentified => $composableBuilder(
    column: $table.isUnidentified,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tempName =>
      $composableBuilder(column: $table.tempName, builder: (column) => column);

  GeneratedColumn<DateTime> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get arrivalMode => $composableBuilder(
    column: $table.arrivalMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get presentingEmergency => $composableBuilder(
    column: $table.presentingEmergency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triageCategory => $composableBuilder(
    column: $table.triageCategory,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get triageTime => $composableBuilder(
    column: $table.triageTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get systolicBP => $composableBuilder(
    column: $table.systolicBP,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diastolicBP => $composableBuilder(
    column: $table.diastolicBP,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heartRate =>
      $composableBuilder(column: $table.heartRate, builder: (column) => column);

  GeneratedColumn<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => column,
  );

  GeneratedColumn<double> get spO2 =>
      $composableBuilder(column: $table.spO2, builder: (column) => column);

  GeneratedColumn<String> get consciousnessLevel => $composableBuilder(
    column: $table.consciousnessLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get painScore =>
      $composableBuilder(column: $table.painScore, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get outcomeTime => $composableBuilder(
    column: $table.outcomeTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triagedByName => $composableBuilder(
    column: $table.triagedByName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triagedByEmployeeNo => $composableBuilder(
    column: $table.triagedByEmployeeNo,
    builder: (column) => column,
  );
}

class $$LocalEmergencyRegistrationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalEmergencyRegistrationsTable,
          LocalEmergencyRegistration,
          $$LocalEmergencyRegistrationsTableFilterComposer,
          $$LocalEmergencyRegistrationsTableOrderingComposer,
          $$LocalEmergencyRegistrationsTableAnnotationComposer,
          $$LocalEmergencyRegistrationsTableCreateCompanionBuilder,
          $$LocalEmergencyRegistrationsTableUpdateCompanionBuilder,
          (
            LocalEmergencyRegistration,
            BaseReferences<
              _$AppDatabase,
              $LocalEmergencyRegistrationsTable,
              LocalEmergencyRegistration
            >,
          ),
          LocalEmergencyRegistration,
          PrefetchHooks Function()
        > {
  $$LocalEmergencyRegistrationsTableTableManager(
    _$AppDatabase db,
    $LocalEmergencyRegistrationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalEmergencyRegistrationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalEmergencyRegistrationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalEmergencyRegistrationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> patientId = const Value.absent(),
                Value<bool> isUnidentified = const Value.absent(),
                Value<String?> tempName = const Value.absent(),
                Value<DateTime?> arrivalTime = const Value.absent(),
                Value<String?> arrivalMode = const Value.absent(),
                Value<String> presentingEmergency = const Value.absent(),
                Value<String> triageCategory = const Value.absent(),
                Value<DateTime?> triageTime = const Value.absent(),
                Value<int?> systolicBP = const Value.absent(),
                Value<int?> diastolicBP = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
                Value<int?> respiratoryRate = const Value.absent(),
                Value<double?> temperature = const Value.absent(),
                Value<double?> spO2 = const Value.absent(),
                Value<String?> consciousnessLevel = const Value.absent(),
                Value<int?> painScore = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<DateTime?> outcomeTime = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> triagedByName = const Value.absent(),
                Value<String?> triagedByEmployeeNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalEmergencyRegistrationsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                isUnidentified: isUnidentified,
                tempName: tempName,
                arrivalTime: arrivalTime,
                arrivalMode: arrivalMode,
                presentingEmergency: presentingEmergency,
                triageCategory: triageCategory,
                triageTime: triageTime,
                systolicBP: systolicBP,
                diastolicBP: diastolicBP,
                heartRate: heartRate,
                respiratoryRate: respiratoryRate,
                temperature: temperature,
                spO2: spO2,
                consciousnessLevel: consciousnessLevel,
                painScore: painScore,
                outcome: outcome,
                outcomeTime: outcomeTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                triagedByName: triagedByName,
                triagedByEmployeeNo: triagedByEmployeeNo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> patientId = const Value.absent(),
                Value<bool> isUnidentified = const Value.absent(),
                Value<String?> tempName = const Value.absent(),
                Value<DateTime?> arrivalTime = const Value.absent(),
                Value<String?> arrivalMode = const Value.absent(),
                required String presentingEmergency,
                Value<String> triageCategory = const Value.absent(),
                Value<DateTime?> triageTime = const Value.absent(),
                Value<int?> systolicBP = const Value.absent(),
                Value<int?> diastolicBP = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
                Value<int?> respiratoryRate = const Value.absent(),
                Value<double?> temperature = const Value.absent(),
                Value<double?> spO2 = const Value.absent(),
                Value<String?> consciousnessLevel = const Value.absent(),
                Value<int?> painScore = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<DateTime?> outcomeTime = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> triagedByName = const Value.absent(),
                Value<String?> triagedByEmployeeNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalEmergencyRegistrationsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                isUnidentified: isUnidentified,
                tempName: tempName,
                arrivalTime: arrivalTime,
                arrivalMode: arrivalMode,
                presentingEmergency: presentingEmergency,
                triageCategory: triageCategory,
                triageTime: triageTime,
                systolicBP: systolicBP,
                diastolicBP: diastolicBP,
                heartRate: heartRate,
                respiratoryRate: respiratoryRate,
                temperature: temperature,
                spO2: spO2,
                consciousnessLevel: consciousnessLevel,
                painScore: painScore,
                outcome: outcome,
                outcomeTime: outcomeTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                triagedByName: triagedByName,
                triagedByEmployeeNo: triagedByEmployeeNo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalEmergencyRegistrationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalEmergencyRegistrationsTable,
      LocalEmergencyRegistration,
      $$LocalEmergencyRegistrationsTableFilterComposer,
      $$LocalEmergencyRegistrationsTableOrderingComposer,
      $$LocalEmergencyRegistrationsTableAnnotationComposer,
      $$LocalEmergencyRegistrationsTableCreateCompanionBuilder,
      $$LocalEmergencyRegistrationsTableUpdateCompanionBuilder,
      (
        LocalEmergencyRegistration,
        BaseReferences<
          _$AppDatabase,
          $LocalEmergencyRegistrationsTable,
          LocalEmergencyRegistration
        >,
      ),
      LocalEmergencyRegistration,
      PrefetchHooks Function()
    >;
typedef $$LocalIcuAdmissionsTableCreateCompanionBuilder =
    LocalIcuAdmissionsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      required String patientId,
      required String admissionId,
      Value<String> icuType,
      required String admissionReason,
      Value<int?> apacheScore,
      Value<int?> sofaScore,
      Value<bool> ventilated,
      Value<String?> ventilationMode,
      Value<double?> fio2,
      Value<double?> peep,
      Value<bool> onVasopressors,
      Value<String?> vasopressorDetails,
      Value<bool> onRenalSupport,
      Value<String?> renalSupportDetails,
      Value<String?> sedationScore,
      Value<bool> sepsisAlert,
      Value<DateTime?> admittedAt,
      Value<DateTime?> dischargedAt,
      Value<String?> dischargeDestination,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> wardName,
      Value<String?> bedNumber,
      Value<String?> admittedByName,
      Value<String?> admittedByEmployeeNo,
      Value<int> rowid,
    });
typedef $$LocalIcuAdmissionsTableUpdateCompanionBuilder =
    LocalIcuAdmissionsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String> patientId,
      Value<String> admissionId,
      Value<String> icuType,
      Value<String> admissionReason,
      Value<int?> apacheScore,
      Value<int?> sofaScore,
      Value<bool> ventilated,
      Value<String?> ventilationMode,
      Value<double?> fio2,
      Value<double?> peep,
      Value<bool> onVasopressors,
      Value<String?> vasopressorDetails,
      Value<bool> onRenalSupport,
      Value<String?> renalSupportDetails,
      Value<String?> sedationScore,
      Value<bool> sepsisAlert,
      Value<DateTime?> admittedAt,
      Value<DateTime?> dischargedAt,
      Value<String?> dischargeDestination,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> wardName,
      Value<String?> bedNumber,
      Value<String?> admittedByName,
      Value<String?> admittedByEmployeeNo,
      Value<int> rowid,
    });

class $$LocalIcuAdmissionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalIcuAdmissionsTable> {
  $$LocalIcuAdmissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admissionId => $composableBuilder(
    column: $table.admissionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icuType => $composableBuilder(
    column: $table.icuType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admissionReason => $composableBuilder(
    column: $table.admissionReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get apacheScore => $composableBuilder(
    column: $table.apacheScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sofaScore => $composableBuilder(
    column: $table.sofaScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ventilated => $composableBuilder(
    column: $table.ventilated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ventilationMode => $composableBuilder(
    column: $table.ventilationMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fio2 => $composableBuilder(
    column: $table.fio2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get peep => $composableBuilder(
    column: $table.peep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onVasopressors => $composableBuilder(
    column: $table.onVasopressors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vasopressorDetails => $composableBuilder(
    column: $table.vasopressorDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onRenalSupport => $composableBuilder(
    column: $table.onRenalSupport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get renalSupportDetails => $composableBuilder(
    column: $table.renalSupportDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sedationScore => $composableBuilder(
    column: $table.sedationScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sepsisAlert => $composableBuilder(
    column: $table.sepsisAlert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get admittedAt => $composableBuilder(
    column: $table.admittedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dischargedAt => $composableBuilder(
    column: $table.dischargedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dischargeDestination => $composableBuilder(
    column: $table.dischargeDestination,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wardName => $composableBuilder(
    column: $table.wardName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bedNumber => $composableBuilder(
    column: $table.bedNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admittedByName => $composableBuilder(
    column: $table.admittedByName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admittedByEmployeeNo => $composableBuilder(
    column: $table.admittedByEmployeeNo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalIcuAdmissionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalIcuAdmissionsTable> {
  $$LocalIcuAdmissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admissionId => $composableBuilder(
    column: $table.admissionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icuType => $composableBuilder(
    column: $table.icuType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admissionReason => $composableBuilder(
    column: $table.admissionReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get apacheScore => $composableBuilder(
    column: $table.apacheScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sofaScore => $composableBuilder(
    column: $table.sofaScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ventilated => $composableBuilder(
    column: $table.ventilated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ventilationMode => $composableBuilder(
    column: $table.ventilationMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fio2 => $composableBuilder(
    column: $table.fio2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get peep => $composableBuilder(
    column: $table.peep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onVasopressors => $composableBuilder(
    column: $table.onVasopressors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vasopressorDetails => $composableBuilder(
    column: $table.vasopressorDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onRenalSupport => $composableBuilder(
    column: $table.onRenalSupport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renalSupportDetails => $composableBuilder(
    column: $table.renalSupportDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sedationScore => $composableBuilder(
    column: $table.sedationScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sepsisAlert => $composableBuilder(
    column: $table.sepsisAlert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get admittedAt => $composableBuilder(
    column: $table.admittedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dischargedAt => $composableBuilder(
    column: $table.dischargedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dischargeDestination => $composableBuilder(
    column: $table.dischargeDestination,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wardName => $composableBuilder(
    column: $table.wardName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bedNumber => $composableBuilder(
    column: $table.bedNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admittedByName => $composableBuilder(
    column: $table.admittedByName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admittedByEmployeeNo => $composableBuilder(
    column: $table.admittedByEmployeeNo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalIcuAdmissionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalIcuAdmissionsTable> {
  $$LocalIcuAdmissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get admissionId => $composableBuilder(
    column: $table.admissionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get icuType =>
      $composableBuilder(column: $table.icuType, builder: (column) => column);

  GeneratedColumn<String> get admissionReason => $composableBuilder(
    column: $table.admissionReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get apacheScore => $composableBuilder(
    column: $table.apacheScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sofaScore =>
      $composableBuilder(column: $table.sofaScore, builder: (column) => column);

  GeneratedColumn<bool> get ventilated => $composableBuilder(
    column: $table.ventilated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ventilationMode => $composableBuilder(
    column: $table.ventilationMode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fio2 =>
      $composableBuilder(column: $table.fio2, builder: (column) => column);

  GeneratedColumn<double> get peep =>
      $composableBuilder(column: $table.peep, builder: (column) => column);

  GeneratedColumn<bool> get onVasopressors => $composableBuilder(
    column: $table.onVasopressors,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vasopressorDetails => $composableBuilder(
    column: $table.vasopressorDetails,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onRenalSupport => $composableBuilder(
    column: $table.onRenalSupport,
    builder: (column) => column,
  );

  GeneratedColumn<String> get renalSupportDetails => $composableBuilder(
    column: $table.renalSupportDetails,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sedationScore => $composableBuilder(
    column: $table.sedationScore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sepsisAlert => $composableBuilder(
    column: $table.sepsisAlert,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get admittedAt => $composableBuilder(
    column: $table.admittedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dischargedAt => $composableBuilder(
    column: $table.dischargedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dischargeDestination => $composableBuilder(
    column: $table.dischargeDestination,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wardName =>
      $composableBuilder(column: $table.wardName, builder: (column) => column);

  GeneratedColumn<String> get bedNumber =>
      $composableBuilder(column: $table.bedNumber, builder: (column) => column);

  GeneratedColumn<String> get admittedByName => $composableBuilder(
    column: $table.admittedByName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get admittedByEmployeeNo => $composableBuilder(
    column: $table.admittedByEmployeeNo,
    builder: (column) => column,
  );
}

class $$LocalIcuAdmissionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalIcuAdmissionsTable,
          LocalIcuAdmission,
          $$LocalIcuAdmissionsTableFilterComposer,
          $$LocalIcuAdmissionsTableOrderingComposer,
          $$LocalIcuAdmissionsTableAnnotationComposer,
          $$LocalIcuAdmissionsTableCreateCompanionBuilder,
          $$LocalIcuAdmissionsTableUpdateCompanionBuilder,
          (
            LocalIcuAdmission,
            BaseReferences<
              _$AppDatabase,
              $LocalIcuAdmissionsTable,
              LocalIcuAdmission
            >,
          ),
          LocalIcuAdmission,
          PrefetchHooks Function()
        > {
  $$LocalIcuAdmissionsTableTableManager(
    _$AppDatabase db,
    $LocalIcuAdmissionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalIcuAdmissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalIcuAdmissionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalIcuAdmissionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String> admissionId = const Value.absent(),
                Value<String> icuType = const Value.absent(),
                Value<String> admissionReason = const Value.absent(),
                Value<int?> apacheScore = const Value.absent(),
                Value<int?> sofaScore = const Value.absent(),
                Value<bool> ventilated = const Value.absent(),
                Value<String?> ventilationMode = const Value.absent(),
                Value<double?> fio2 = const Value.absent(),
                Value<double?> peep = const Value.absent(),
                Value<bool> onVasopressors = const Value.absent(),
                Value<String?> vasopressorDetails = const Value.absent(),
                Value<bool> onRenalSupport = const Value.absent(),
                Value<String?> renalSupportDetails = const Value.absent(),
                Value<String?> sedationScore = const Value.absent(),
                Value<bool> sepsisAlert = const Value.absent(),
                Value<DateTime?> admittedAt = const Value.absent(),
                Value<DateTime?> dischargedAt = const Value.absent(),
                Value<String?> dischargeDestination = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> wardName = const Value.absent(),
                Value<String?> bedNumber = const Value.absent(),
                Value<String?> admittedByName = const Value.absent(),
                Value<String?> admittedByEmployeeNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalIcuAdmissionsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                admissionId: admissionId,
                icuType: icuType,
                admissionReason: admissionReason,
                apacheScore: apacheScore,
                sofaScore: sofaScore,
                ventilated: ventilated,
                ventilationMode: ventilationMode,
                fio2: fio2,
                peep: peep,
                onVasopressors: onVasopressors,
                vasopressorDetails: vasopressorDetails,
                onRenalSupport: onRenalSupport,
                renalSupportDetails: renalSupportDetails,
                sedationScore: sedationScore,
                sepsisAlert: sepsisAlert,
                admittedAt: admittedAt,
                dischargedAt: dischargedAt,
                dischargeDestination: dischargeDestination,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                wardName: wardName,
                bedNumber: bedNumber,
                admittedByName: admittedByName,
                admittedByEmployeeNo: admittedByEmployeeNo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                required String patientId,
                required String admissionId,
                Value<String> icuType = const Value.absent(),
                required String admissionReason,
                Value<int?> apacheScore = const Value.absent(),
                Value<int?> sofaScore = const Value.absent(),
                Value<bool> ventilated = const Value.absent(),
                Value<String?> ventilationMode = const Value.absent(),
                Value<double?> fio2 = const Value.absent(),
                Value<double?> peep = const Value.absent(),
                Value<bool> onVasopressors = const Value.absent(),
                Value<String?> vasopressorDetails = const Value.absent(),
                Value<bool> onRenalSupport = const Value.absent(),
                Value<String?> renalSupportDetails = const Value.absent(),
                Value<String?> sedationScore = const Value.absent(),
                Value<bool> sepsisAlert = const Value.absent(),
                Value<DateTime?> admittedAt = const Value.absent(),
                Value<DateTime?> dischargedAt = const Value.absent(),
                Value<String?> dischargeDestination = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> wardName = const Value.absent(),
                Value<String?> bedNumber = const Value.absent(),
                Value<String?> admittedByName = const Value.absent(),
                Value<String?> admittedByEmployeeNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalIcuAdmissionsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                admissionId: admissionId,
                icuType: icuType,
                admissionReason: admissionReason,
                apacheScore: apacheScore,
                sofaScore: sofaScore,
                ventilated: ventilated,
                ventilationMode: ventilationMode,
                fio2: fio2,
                peep: peep,
                onVasopressors: onVasopressors,
                vasopressorDetails: vasopressorDetails,
                onRenalSupport: onRenalSupport,
                renalSupportDetails: renalSupportDetails,
                sedationScore: sedationScore,
                sepsisAlert: sepsisAlert,
                admittedAt: admittedAt,
                dischargedAt: dischargedAt,
                dischargeDestination: dischargeDestination,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                wardName: wardName,
                bedNumber: bedNumber,
                admittedByName: admittedByName,
                admittedByEmployeeNo: admittedByEmployeeNo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalIcuAdmissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalIcuAdmissionsTable,
      LocalIcuAdmission,
      $$LocalIcuAdmissionsTableFilterComposer,
      $$LocalIcuAdmissionsTableOrderingComposer,
      $$LocalIcuAdmissionsTableAnnotationComposer,
      $$LocalIcuAdmissionsTableCreateCompanionBuilder,
      $$LocalIcuAdmissionsTableUpdateCompanionBuilder,
      (
        LocalIcuAdmission,
        BaseReferences<
          _$AppDatabase,
          $LocalIcuAdmissionsTable,
          LocalIcuAdmission
        >,
      ),
      LocalIcuAdmission,
      PrefetchHooks Function()
    >;
typedef $$LocalIcuObservationsTableCreateCompanionBuilder =
    LocalIcuObservationsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      required String icuAdmissionId,
      Value<String?> patientId,
      Value<DateTime?> observedAt,
      Value<double?> temperature,
      Value<int?> bpSystolic,
      Value<int?> bpDiastolic,
      Value<int?> meanArterialPressure,
      Value<int?> heartRate,
      Value<int?> respiratoryRate,
      Value<double?> spo2,
      Value<double?> etco2,
      Value<int?> gcsTotal,
      Value<int?> rassScore,
      Value<String?> pupilLeft,
      Value<String?> pupilRight,
      Value<double?> urineOutputMlHr,
      Value<int?> cvp,
      Value<int?> icp,
      Value<String?> notes,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<int> rowid,
    });
typedef $$LocalIcuObservationsTableUpdateCompanionBuilder =
    LocalIcuObservationsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String> icuAdmissionId,
      Value<String?> patientId,
      Value<DateTime?> observedAt,
      Value<double?> temperature,
      Value<int?> bpSystolic,
      Value<int?> bpDiastolic,
      Value<int?> meanArterialPressure,
      Value<int?> heartRate,
      Value<int?> respiratoryRate,
      Value<double?> spo2,
      Value<double?> etco2,
      Value<int?> gcsTotal,
      Value<int?> rassScore,
      Value<String?> pupilLeft,
      Value<String?> pupilRight,
      Value<double?> urineOutputMlHr,
      Value<int?> cvp,
      Value<int?> icp,
      Value<String?> notes,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<int> rowid,
    });

class $$LocalIcuObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalIcuObservationsTable> {
  $$LocalIcuObservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icuAdmissionId => $composableBuilder(
    column: $table.icuAdmissionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpSystolic => $composableBuilder(
    column: $table.bpSystolic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpDiastolic => $composableBuilder(
    column: $table.bpDiastolic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get meanArterialPressure => $composableBuilder(
    column: $table.meanArterialPressure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get spo2 => $composableBuilder(
    column: $table.spo2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get etco2 => $composableBuilder(
    column: $table.etco2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gcsTotal => $composableBuilder(
    column: $table.gcsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rassScore => $composableBuilder(
    column: $table.rassScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pupilLeft => $composableBuilder(
    column: $table.pupilLeft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pupilRight => $composableBuilder(
    column: $table.pupilRight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get urineOutputMlHr => $composableBuilder(
    column: $table.urineOutputMlHr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cvp => $composableBuilder(
    column: $table.cvp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get icp => $composableBuilder(
    column: $table.icp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalIcuObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalIcuObservationsTable> {
  $$LocalIcuObservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icuAdmissionId => $composableBuilder(
    column: $table.icuAdmissionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpSystolic => $composableBuilder(
    column: $table.bpSystolic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpDiastolic => $composableBuilder(
    column: $table.bpDiastolic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get meanArterialPressure => $composableBuilder(
    column: $table.meanArterialPressure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get spo2 => $composableBuilder(
    column: $table.spo2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get etco2 => $composableBuilder(
    column: $table.etco2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gcsTotal => $composableBuilder(
    column: $table.gcsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rassScore => $composableBuilder(
    column: $table.rassScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pupilLeft => $composableBuilder(
    column: $table.pupilLeft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pupilRight => $composableBuilder(
    column: $table.pupilRight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get urineOutputMlHr => $composableBuilder(
    column: $table.urineOutputMlHr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cvp => $composableBuilder(
    column: $table.cvp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get icp => $composableBuilder(
    column: $table.icp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalIcuObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalIcuObservationsTable> {
  $$LocalIcuObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get icuAdmissionId => $composableBuilder(
    column: $table.icuAdmissionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpSystolic => $composableBuilder(
    column: $table.bpSystolic,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpDiastolic => $composableBuilder(
    column: $table.bpDiastolic,
    builder: (column) => column,
  );

  GeneratedColumn<int> get meanArterialPressure => $composableBuilder(
    column: $table.meanArterialPressure,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heartRate =>
      $composableBuilder(column: $table.heartRate, builder: (column) => column);

  GeneratedColumn<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get spo2 =>
      $composableBuilder(column: $table.spo2, builder: (column) => column);

  GeneratedColumn<double> get etco2 =>
      $composableBuilder(column: $table.etco2, builder: (column) => column);

  GeneratedColumn<int> get gcsTotal =>
      $composableBuilder(column: $table.gcsTotal, builder: (column) => column);

  GeneratedColumn<int> get rassScore =>
      $composableBuilder(column: $table.rassScore, builder: (column) => column);

  GeneratedColumn<String> get pupilLeft =>
      $composableBuilder(column: $table.pupilLeft, builder: (column) => column);

  GeneratedColumn<String> get pupilRight => $composableBuilder(
    column: $table.pupilRight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get urineOutputMlHr => $composableBuilder(
    column: $table.urineOutputMlHr,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cvp =>
      $composableBuilder(column: $table.cvp, builder: (column) => column);

  GeneratedColumn<int> get icp =>
      $composableBuilder(column: $table.icp, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );
}

class $$LocalIcuObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalIcuObservationsTable,
          LocalIcuObservation,
          $$LocalIcuObservationsTableFilterComposer,
          $$LocalIcuObservationsTableOrderingComposer,
          $$LocalIcuObservationsTableAnnotationComposer,
          $$LocalIcuObservationsTableCreateCompanionBuilder,
          $$LocalIcuObservationsTableUpdateCompanionBuilder,
          (
            LocalIcuObservation,
            BaseReferences<
              _$AppDatabase,
              $LocalIcuObservationsTable,
              LocalIcuObservation
            >,
          ),
          LocalIcuObservation,
          PrefetchHooks Function()
        > {
  $$LocalIcuObservationsTableTableManager(
    _$AppDatabase db,
    $LocalIcuObservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalIcuObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalIcuObservationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalIcuObservationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String> icuAdmissionId = const Value.absent(),
                Value<String?> patientId = const Value.absent(),
                Value<DateTime?> observedAt = const Value.absent(),
                Value<double?> temperature = const Value.absent(),
                Value<int?> bpSystolic = const Value.absent(),
                Value<int?> bpDiastolic = const Value.absent(),
                Value<int?> meanArterialPressure = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
                Value<int?> respiratoryRate = const Value.absent(),
                Value<double?> spo2 = const Value.absent(),
                Value<double?> etco2 = const Value.absent(),
                Value<int?> gcsTotal = const Value.absent(),
                Value<int?> rassScore = const Value.absent(),
                Value<String?> pupilLeft = const Value.absent(),
                Value<String?> pupilRight = const Value.absent(),
                Value<double?> urineOutputMlHr = const Value.absent(),
                Value<int?> cvp = const Value.absent(),
                Value<int?> icp = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalIcuObservationsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                icuAdmissionId: icuAdmissionId,
                patientId: patientId,
                observedAt: observedAt,
                temperature: temperature,
                bpSystolic: bpSystolic,
                bpDiastolic: bpDiastolic,
                meanArterialPressure: meanArterialPressure,
                heartRate: heartRate,
                respiratoryRate: respiratoryRate,
                spo2: spo2,
                etco2: etco2,
                gcsTotal: gcsTotal,
                rassScore: rassScore,
                pupilLeft: pupilLeft,
                pupilRight: pupilRight,
                urineOutputMlHr: urineOutputMlHr,
                cvp: cvp,
                icp: icp,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                required String icuAdmissionId,
                Value<String?> patientId = const Value.absent(),
                Value<DateTime?> observedAt = const Value.absent(),
                Value<double?> temperature = const Value.absent(),
                Value<int?> bpSystolic = const Value.absent(),
                Value<int?> bpDiastolic = const Value.absent(),
                Value<int?> meanArterialPressure = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
                Value<int?> respiratoryRate = const Value.absent(),
                Value<double?> spo2 = const Value.absent(),
                Value<double?> etco2 = const Value.absent(),
                Value<int?> gcsTotal = const Value.absent(),
                Value<int?> rassScore = const Value.absent(),
                Value<String?> pupilLeft = const Value.absent(),
                Value<String?> pupilRight = const Value.absent(),
                Value<double?> urineOutputMlHr = const Value.absent(),
                Value<int?> cvp = const Value.absent(),
                Value<int?> icp = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalIcuObservationsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                icuAdmissionId: icuAdmissionId,
                patientId: patientId,
                observedAt: observedAt,
                temperature: temperature,
                bpSystolic: bpSystolic,
                bpDiastolic: bpDiastolic,
                meanArterialPressure: meanArterialPressure,
                heartRate: heartRate,
                respiratoryRate: respiratoryRate,
                spo2: spo2,
                etco2: etco2,
                gcsTotal: gcsTotal,
                rassScore: rassScore,
                pupilLeft: pupilLeft,
                pupilRight: pupilRight,
                urineOutputMlHr: urineOutputMlHr,
                cvp: cvp,
                icp: icp,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalIcuObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalIcuObservationsTable,
      LocalIcuObservation,
      $$LocalIcuObservationsTableFilterComposer,
      $$LocalIcuObservationsTableOrderingComposer,
      $$LocalIcuObservationsTableAnnotationComposer,
      $$LocalIcuObservationsTableCreateCompanionBuilder,
      $$LocalIcuObservationsTableUpdateCompanionBuilder,
      (
        LocalIcuObservation,
        BaseReferences<
          _$AppDatabase,
          $LocalIcuObservationsTable,
          LocalIcuObservation
        >,
      ),
      LocalIcuObservation,
      PrefetchHooks Function()
    >;
typedef $$LocalInfusionsTableCreateCompanionBuilder =
    LocalInfusionsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      Value<String?> patientId,
      required String admissionId,
      required String drugName,
      Value<String?> concentration,
      Value<double?> rateMlHr,
      Value<double?> totalVolumeMl,
      Value<String> route,
      Value<DateTime?> startedAt,
      Value<DateTime?> stoppedAt,
      Value<String?> reason,
      Value<String?> notes,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<int> rowid,
    });
typedef $$LocalInfusionsTableUpdateCompanionBuilder =
    LocalInfusionsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String?> patientId,
      Value<String> admissionId,
      Value<String> drugName,
      Value<String?> concentration,
      Value<double?> rateMlHr,
      Value<double?> totalVolumeMl,
      Value<String> route,
      Value<DateTime?> startedAt,
      Value<DateTime?> stoppedAt,
      Value<String?> reason,
      Value<String?> notes,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<int> rowid,
    });

class $$LocalInfusionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalInfusionsTable> {
  $$LocalInfusionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get admissionId => $composableBuilder(
    column: $table.admissionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drugName => $composableBuilder(
    column: $table.drugName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get concentration => $composableBuilder(
    column: $table.concentration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rateMlHr => $composableBuilder(
    column: $table.rateMlHr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalVolumeMl => $composableBuilder(
    column: $table.totalVolumeMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get stoppedAt => $composableBuilder(
    column: $table.stoppedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalInfusionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalInfusionsTable> {
  $$LocalInfusionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get admissionId => $composableBuilder(
    column: $table.admissionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drugName => $composableBuilder(
    column: $table.drugName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get concentration => $composableBuilder(
    column: $table.concentration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rateMlHr => $composableBuilder(
    column: $table.rateMlHr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalVolumeMl => $composableBuilder(
    column: $table.totalVolumeMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get stoppedAt => $composableBuilder(
    column: $table.stoppedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalInfusionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalInfusionsTable> {
  $$LocalInfusionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get admissionId => $composableBuilder(
    column: $table.admissionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get drugName =>
      $composableBuilder(column: $table.drugName, builder: (column) => column);

  GeneratedColumn<String> get concentration => $composableBuilder(
    column: $table.concentration,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rateMlHr =>
      $composableBuilder(column: $table.rateMlHr, builder: (column) => column);

  GeneratedColumn<double> get totalVolumeMl => $composableBuilder(
    column: $table.totalVolumeMl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get route =>
      $composableBuilder(column: $table.route, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get stoppedAt =>
      $composableBuilder(column: $table.stoppedAt, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );
}

class $$LocalInfusionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalInfusionsTable,
          LocalInfusion,
          $$LocalInfusionsTableFilterComposer,
          $$LocalInfusionsTableOrderingComposer,
          $$LocalInfusionsTableAnnotationComposer,
          $$LocalInfusionsTableCreateCompanionBuilder,
          $$LocalInfusionsTableUpdateCompanionBuilder,
          (
            LocalInfusion,
            BaseReferences<_$AppDatabase, $LocalInfusionsTable, LocalInfusion>,
          ),
          LocalInfusion,
          PrefetchHooks Function()
        > {
  $$LocalInfusionsTableTableManager(
    _$AppDatabase db,
    $LocalInfusionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalInfusionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalInfusionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalInfusionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> patientId = const Value.absent(),
                Value<String> admissionId = const Value.absent(),
                Value<String> drugName = const Value.absent(),
                Value<String?> concentration = const Value.absent(),
                Value<double?> rateMlHr = const Value.absent(),
                Value<double?> totalVolumeMl = const Value.absent(),
                Value<String> route = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> stoppedAt = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalInfusionsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                admissionId: admissionId,
                drugName: drugName,
                concentration: concentration,
                rateMlHr: rateMlHr,
                totalVolumeMl: totalVolumeMl,
                route: route,
                startedAt: startedAt,
                stoppedAt: stoppedAt,
                reason: reason,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                Value<String?> patientId = const Value.absent(),
                required String admissionId,
                required String drugName,
                Value<String?> concentration = const Value.absent(),
                Value<double?> rateMlHr = const Value.absent(),
                Value<double?> totalVolumeMl = const Value.absent(),
                Value<String> route = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> stoppedAt = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalInfusionsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                admissionId: admissionId,
                drugName: drugName,
                concentration: concentration,
                rateMlHr: rateMlHr,
                totalVolumeMl: totalVolumeMl,
                route: route,
                startedAt: startedAt,
                stoppedAt: stoppedAt,
                reason: reason,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalInfusionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalInfusionsTable,
      LocalInfusion,
      $$LocalInfusionsTableFilterComposer,
      $$LocalInfusionsTableOrderingComposer,
      $$LocalInfusionsTableAnnotationComposer,
      $$LocalInfusionsTableCreateCompanionBuilder,
      $$LocalInfusionsTableUpdateCompanionBuilder,
      (
        LocalInfusion,
        BaseReferences<_$AppDatabase, $LocalInfusionsTable, LocalInfusion>,
      ),
      LocalInfusion,
      PrefetchHooks Function()
    >;
typedef $$LocalEncountersTableCreateCompanionBuilder =
    LocalEncountersCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      required String patientId,
      Value<String> encounterType,
      Value<String?> departmentId,
      Value<String?> primaryClinicianId,
      Value<String?> chiefComplaint,
      Value<String?> referralReason,
      Value<String?> referredToDept,
      Value<String?> referredFromFacility,
      Value<String> status,
      Value<String?> outcome,
      Value<DateTime?> endTime,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> departmentName,
      Value<String?> clinicianFullName,
      Value<int> rowid,
    });
typedef $$LocalEncountersTableUpdateCompanionBuilder =
    LocalEncountersCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String> patientId,
      Value<String> encounterType,
      Value<String?> departmentId,
      Value<String?> primaryClinicianId,
      Value<String?> chiefComplaint,
      Value<String?> referralReason,
      Value<String?> referredToDept,
      Value<String?> referredFromFacility,
      Value<String> status,
      Value<String?> outcome,
      Value<DateTime?> endTime,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> departmentName,
      Value<String?> clinicianFullName,
      Value<int> rowid,
    });

class $$LocalEncountersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalEncountersTable> {
  $$LocalEncountersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encounterType => $composableBuilder(
    column: $table.encounterType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryClinicianId => $composableBuilder(
    column: $table.primaryClinicianId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chiefComplaint => $composableBuilder(
    column: $table.chiefComplaint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referralReason => $composableBuilder(
    column: $table.referralReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referredToDept => $composableBuilder(
    column: $table.referredToDept,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referredFromFacility => $composableBuilder(
    column: $table.referredFromFacility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departmentName => $composableBuilder(
    column: $table.departmentName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinicianFullName => $composableBuilder(
    column: $table.clinicianFullName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalEncountersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalEncountersTable> {
  $$LocalEncountersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encounterType => $composableBuilder(
    column: $table.encounterType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryClinicianId => $composableBuilder(
    column: $table.primaryClinicianId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chiefComplaint => $composableBuilder(
    column: $table.chiefComplaint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referralReason => $composableBuilder(
    column: $table.referralReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referredToDept => $composableBuilder(
    column: $table.referredToDept,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referredFromFacility => $composableBuilder(
    column: $table.referredFromFacility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departmentName => $composableBuilder(
    column: $table.departmentName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinicianFullName => $composableBuilder(
    column: $table.clinicianFullName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalEncountersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalEncountersTable> {
  $$LocalEncountersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get encounterType => $composableBuilder(
    column: $table.encounterType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get departmentId => $composableBuilder(
    column: $table.departmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryClinicianId => $composableBuilder(
    column: $table.primaryClinicianId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chiefComplaint => $composableBuilder(
    column: $table.chiefComplaint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referralReason => $composableBuilder(
    column: $table.referralReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referredToDept => $composableBuilder(
    column: $table.referredToDept,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referredFromFacility => $composableBuilder(
    column: $table.referredFromFacility,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get departmentName => $composableBuilder(
    column: $table.departmentName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clinicianFullName => $composableBuilder(
    column: $table.clinicianFullName,
    builder: (column) => column,
  );
}

class $$LocalEncountersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalEncountersTable,
          LocalEncounter,
          $$LocalEncountersTableFilterComposer,
          $$LocalEncountersTableOrderingComposer,
          $$LocalEncountersTableAnnotationComposer,
          $$LocalEncountersTableCreateCompanionBuilder,
          $$LocalEncountersTableUpdateCompanionBuilder,
          (
            LocalEncounter,
            BaseReferences<
              _$AppDatabase,
              $LocalEncountersTable,
              LocalEncounter
            >,
          ),
          LocalEncounter,
          PrefetchHooks Function()
        > {
  $$LocalEncountersTableTableManager(
    _$AppDatabase db,
    $LocalEncountersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalEncountersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalEncountersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalEncountersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String> encounterType = const Value.absent(),
                Value<String?> departmentId = const Value.absent(),
                Value<String?> primaryClinicianId = const Value.absent(),
                Value<String?> chiefComplaint = const Value.absent(),
                Value<String?> referralReason = const Value.absent(),
                Value<String?> referredToDept = const Value.absent(),
                Value<String?> referredFromFacility = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<DateTime?> endTime = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> departmentName = const Value.absent(),
                Value<String?> clinicianFullName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalEncountersCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterType: encounterType,
                departmentId: departmentId,
                primaryClinicianId: primaryClinicianId,
                chiefComplaint: chiefComplaint,
                referralReason: referralReason,
                referredToDept: referredToDept,
                referredFromFacility: referredFromFacility,
                status: status,
                outcome: outcome,
                endTime: endTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                departmentName: departmentName,
                clinicianFullName: clinicianFullName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                required String patientId,
                Value<String> encounterType = const Value.absent(),
                Value<String?> departmentId = const Value.absent(),
                Value<String?> primaryClinicianId = const Value.absent(),
                Value<String?> chiefComplaint = const Value.absent(),
                Value<String?> referralReason = const Value.absent(),
                Value<String?> referredToDept = const Value.absent(),
                Value<String?> referredFromFacility = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<DateTime?> endTime = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> departmentName = const Value.absent(),
                Value<String?> clinicianFullName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalEncountersCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterType: encounterType,
                departmentId: departmentId,
                primaryClinicianId: primaryClinicianId,
                chiefComplaint: chiefComplaint,
                referralReason: referralReason,
                referredToDept: referredToDept,
                referredFromFacility: referredFromFacility,
                status: status,
                outcome: outcome,
                endTime: endTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                departmentName: departmentName,
                clinicianFullName: clinicianFullName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalEncountersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalEncountersTable,
      LocalEncounter,
      $$LocalEncountersTableFilterComposer,
      $$LocalEncountersTableOrderingComposer,
      $$LocalEncountersTableAnnotationComposer,
      $$LocalEncountersTableCreateCompanionBuilder,
      $$LocalEncountersTableUpdateCompanionBuilder,
      (
        LocalEncounter,
        BaseReferences<_$AppDatabase, $LocalEncountersTable, LocalEncounter>,
      ),
      LocalEncounter,
      PrefetchHooks Function()
    >;
typedef $$LocalVitalsTableCreateCompanionBuilder =
    LocalVitalsCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      required String patientId,
      Value<String?> encounterId,
      Value<double?> temperature,
      Value<int?> bpSystolic,
      Value<int?> bpDiastolic,
      Value<int?> pulseRate,
      Value<int?> respiratoryRate,
      Value<double?> oxygenSaturation,
      Value<double?> weight,
      Value<double?> height,
      Value<double?> bmi,
      Value<int?> painScore,
      Value<double?> bloodGlucose,
      Value<int?> gcsEye,
      Value<int?> gcsVerbal,
      Value<int?> gcsMotor,
      Value<int?> earlyWarningScore,
      Value<String?> position,
      Value<String?> notes,
      Value<DateTime?> recordedAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> recordedByName,
      Value<int> rowid,
    });
typedef $$LocalVitalsTableUpdateCompanionBuilder =
    LocalVitalsCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String> patientId,
      Value<String?> encounterId,
      Value<double?> temperature,
      Value<int?> bpSystolic,
      Value<int?> bpDiastolic,
      Value<int?> pulseRate,
      Value<int?> respiratoryRate,
      Value<double?> oxygenSaturation,
      Value<double?> weight,
      Value<double?> height,
      Value<double?> bmi,
      Value<int?> painScore,
      Value<double?> bloodGlucose,
      Value<int?> gcsEye,
      Value<int?> gcsVerbal,
      Value<int?> gcsMotor,
      Value<int?> earlyWarningScore,
      Value<String?> position,
      Value<String?> notes,
      Value<DateTime?> recordedAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> recordedByName,
      Value<int> rowid,
    });

class $$LocalVitalsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalVitalsTable> {
  $$LocalVitalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpSystolic => $composableBuilder(
    column: $table.bpSystolic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpDiastolic => $composableBuilder(
    column: $table.bpDiastolic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseRate => $composableBuilder(
    column: $table.pulseRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get oxygenSaturation => $composableBuilder(
    column: $table.oxygenSaturation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bmi => $composableBuilder(
    column: $table.bmi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get painScore => $composableBuilder(
    column: $table.painScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bloodGlucose => $composableBuilder(
    column: $table.bloodGlucose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gcsEye => $composableBuilder(
    column: $table.gcsEye,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gcsVerbal => $composableBuilder(
    column: $table.gcsVerbal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gcsMotor => $composableBuilder(
    column: $table.gcsMotor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get earlyWarningScore => $composableBuilder(
    column: $table.earlyWarningScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedByName => $composableBuilder(
    column: $table.recordedByName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalVitalsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalVitalsTable> {
  $$LocalVitalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpSystolic => $composableBuilder(
    column: $table.bpSystolic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpDiastolic => $composableBuilder(
    column: $table.bpDiastolic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseRate => $composableBuilder(
    column: $table.pulseRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get oxygenSaturation => $composableBuilder(
    column: $table.oxygenSaturation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bmi => $composableBuilder(
    column: $table.bmi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get painScore => $composableBuilder(
    column: $table.painScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bloodGlucose => $composableBuilder(
    column: $table.bloodGlucose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gcsEye => $composableBuilder(
    column: $table.gcsEye,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gcsVerbal => $composableBuilder(
    column: $table.gcsVerbal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gcsMotor => $composableBuilder(
    column: $table.gcsMotor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get earlyWarningScore => $composableBuilder(
    column: $table.earlyWarningScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedByName => $composableBuilder(
    column: $table.recordedByName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalVitalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalVitalsTable> {
  $$LocalVitalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpSystolic => $composableBuilder(
    column: $table.bpSystolic,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpDiastolic => $composableBuilder(
    column: $table.bpDiastolic,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pulseRate =>
      $composableBuilder(column: $table.pulseRate, builder: (column) => column);

  GeneratedColumn<int> get respiratoryRate => $composableBuilder(
    column: $table.respiratoryRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get oxygenSaturation => $composableBuilder(
    column: $table.oxygenSaturation,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<double> get bmi =>
      $composableBuilder(column: $table.bmi, builder: (column) => column);

  GeneratedColumn<int> get painScore =>
      $composableBuilder(column: $table.painScore, builder: (column) => column);

  GeneratedColumn<double> get bloodGlucose => $composableBuilder(
    column: $table.bloodGlucose,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gcsEye =>
      $composableBuilder(column: $table.gcsEye, builder: (column) => column);

  GeneratedColumn<int> get gcsVerbal =>
      $composableBuilder(column: $table.gcsVerbal, builder: (column) => column);

  GeneratedColumn<int> get gcsMotor =>
      $composableBuilder(column: $table.gcsMotor, builder: (column) => column);

  GeneratedColumn<int> get earlyWarningScore => $composableBuilder(
    column: $table.earlyWarningScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordedByName => $composableBuilder(
    column: $table.recordedByName,
    builder: (column) => column,
  );
}

class $$LocalVitalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalVitalsTable,
          LocalVital,
          $$LocalVitalsTableFilterComposer,
          $$LocalVitalsTableOrderingComposer,
          $$LocalVitalsTableAnnotationComposer,
          $$LocalVitalsTableCreateCompanionBuilder,
          $$LocalVitalsTableUpdateCompanionBuilder,
          (
            LocalVital,
            BaseReferences<_$AppDatabase, $LocalVitalsTable, LocalVital>,
          ),
          LocalVital,
          PrefetchHooks Function()
        > {
  $$LocalVitalsTableTableManager(_$AppDatabase db, $LocalVitalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalVitalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalVitalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalVitalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String?> encounterId = const Value.absent(),
                Value<double?> temperature = const Value.absent(),
                Value<int?> bpSystolic = const Value.absent(),
                Value<int?> bpDiastolic = const Value.absent(),
                Value<int?> pulseRate = const Value.absent(),
                Value<int?> respiratoryRate = const Value.absent(),
                Value<double?> oxygenSaturation = const Value.absent(),
                Value<double?> weight = const Value.absent(),
                Value<double?> height = const Value.absent(),
                Value<double?> bmi = const Value.absent(),
                Value<int?> painScore = const Value.absent(),
                Value<double?> bloodGlucose = const Value.absent(),
                Value<int?> gcsEye = const Value.absent(),
                Value<int?> gcsVerbal = const Value.absent(),
                Value<int?> gcsMotor = const Value.absent(),
                Value<int?> earlyWarningScore = const Value.absent(),
                Value<String?> position = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> recordedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> recordedByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalVitalsCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterId: encounterId,
                temperature: temperature,
                bpSystolic: bpSystolic,
                bpDiastolic: bpDiastolic,
                pulseRate: pulseRate,
                respiratoryRate: respiratoryRate,
                oxygenSaturation: oxygenSaturation,
                weight: weight,
                height: height,
                bmi: bmi,
                painScore: painScore,
                bloodGlucose: bloodGlucose,
                gcsEye: gcsEye,
                gcsVerbal: gcsVerbal,
                gcsMotor: gcsMotor,
                earlyWarningScore: earlyWarningScore,
                position: position,
                notes: notes,
                recordedAt: recordedAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                recordedByName: recordedByName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                required String patientId,
                Value<String?> encounterId = const Value.absent(),
                Value<double?> temperature = const Value.absent(),
                Value<int?> bpSystolic = const Value.absent(),
                Value<int?> bpDiastolic = const Value.absent(),
                Value<int?> pulseRate = const Value.absent(),
                Value<int?> respiratoryRate = const Value.absent(),
                Value<double?> oxygenSaturation = const Value.absent(),
                Value<double?> weight = const Value.absent(),
                Value<double?> height = const Value.absent(),
                Value<double?> bmi = const Value.absent(),
                Value<int?> painScore = const Value.absent(),
                Value<double?> bloodGlucose = const Value.absent(),
                Value<int?> gcsEye = const Value.absent(),
                Value<int?> gcsVerbal = const Value.absent(),
                Value<int?> gcsMotor = const Value.absent(),
                Value<int?> earlyWarningScore = const Value.absent(),
                Value<String?> position = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> recordedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> recordedByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalVitalsCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterId: encounterId,
                temperature: temperature,
                bpSystolic: bpSystolic,
                bpDiastolic: bpDiastolic,
                pulseRate: pulseRate,
                respiratoryRate: respiratoryRate,
                oxygenSaturation: oxygenSaturation,
                weight: weight,
                height: height,
                bmi: bmi,
                painScore: painScore,
                bloodGlucose: bloodGlucose,
                gcsEye: gcsEye,
                gcsVerbal: gcsVerbal,
                gcsMotor: gcsMotor,
                earlyWarningScore: earlyWarningScore,
                position: position,
                notes: notes,
                recordedAt: recordedAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                recordedByName: recordedByName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalVitalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalVitalsTable,
      LocalVital,
      $$LocalVitalsTableFilterComposer,
      $$LocalVitalsTableOrderingComposer,
      $$LocalVitalsTableAnnotationComposer,
      $$LocalVitalsTableCreateCompanionBuilder,
      $$LocalVitalsTableUpdateCompanionBuilder,
      (
        LocalVital,
        BaseReferences<_$AppDatabase, $LocalVitalsTable, LocalVital>,
      ),
      LocalVital,
      PrefetchHooks Function()
    >;
typedef $$LocalLabOrdersTableCreateCompanionBuilder =
    LocalLabOrdersCompanion Function({
      required String id,
      Value<String?> localOnlyId,
      required String patientId,
      Value<String?> encounterId,
      Value<String?> panelId,
      Value<String?> testName,
      Value<String?> clinicalIndication,
      Value<String> priority,
      Value<String?> sampleType,
      Value<String> status,
      Value<DateTime?> specimenCollectedAt,
      Value<DateTime?> specimenReceivedAt,
      Value<String?> orderedBy,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> orderedByName,
      Value<int> rowid,
    });
typedef $$LocalLabOrdersTableUpdateCompanionBuilder =
    LocalLabOrdersCompanion Function({
      Value<String> id,
      Value<String?> localOnlyId,
      Value<String> patientId,
      Value<String?> encounterId,
      Value<String?> panelId,
      Value<String?> testName,
      Value<String?> clinicalIndication,
      Value<String> priority,
      Value<String?> sampleType,
      Value<String> status,
      Value<DateTime?> specimenCollectedAt,
      Value<DateTime?> specimenReceivedAt,
      Value<String?> orderedBy,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> version,
      Value<bool> hasPendingChanges,
      Value<String?> patientFirstName,
      Value<String?> patientLastName,
      Value<String?> patientHospitalNo,
      Value<String?> orderedByName,
      Value<int> rowid,
    });

class $$LocalLabOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalLabOrdersTable> {
  $$LocalLabOrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get panelId => $composableBuilder(
    column: $table.panelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get testName => $composableBuilder(
    column: $table.testName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinicalIndication => $composableBuilder(
    column: $table.clinicalIndication,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sampleType => $composableBuilder(
    column: $table.sampleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get specimenCollectedAt => $composableBuilder(
    column: $table.specimenCollectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get specimenReceivedAt => $composableBuilder(
    column: $table.specimenReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderedBy => $composableBuilder(
    column: $table.orderedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderedByName => $composableBuilder(
    column: $table.orderedByName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalLabOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalLabOrdersTable> {
  $$LocalLabOrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get panelId => $composableBuilder(
    column: $table.panelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get testName => $composableBuilder(
    column: $table.testName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinicalIndication => $composableBuilder(
    column: $table.clinicalIndication,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sampleType => $composableBuilder(
    column: $table.sampleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get specimenCollectedAt => $composableBuilder(
    column: $table.specimenCollectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get specimenReceivedAt => $composableBuilder(
    column: $table.specimenReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderedBy => $composableBuilder(
    column: $table.orderedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderedByName => $composableBuilder(
    column: $table.orderedByName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalLabOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalLabOrdersTable> {
  $$LocalLabOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localOnlyId => $composableBuilder(
    column: $table.localOnlyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get panelId =>
      $composableBuilder(column: $table.panelId, builder: (column) => column);

  GeneratedColumn<String> get testName =>
      $composableBuilder(column: $table.testName, builder: (column) => column);

  GeneratedColumn<String> get clinicalIndication => $composableBuilder(
    column: $table.clinicalIndication,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get sampleType => $composableBuilder(
    column: $table.sampleType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get specimenCollectedAt => $composableBuilder(
    column: $table.specimenCollectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get specimenReceivedAt => $composableBuilder(
    column: $table.specimenReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderedBy =>
      $composableBuilder(column: $table.orderedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get hasPendingChanges => $composableBuilder(
    column: $table.hasPendingChanges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientFirstName => $composableBuilder(
    column: $table.patientFirstName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientLastName => $composableBuilder(
    column: $table.patientLastName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientHospitalNo => $composableBuilder(
    column: $table.patientHospitalNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderedByName => $composableBuilder(
    column: $table.orderedByName,
    builder: (column) => column,
  );
}

class $$LocalLabOrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalLabOrdersTable,
          LocalLabOrder,
          $$LocalLabOrdersTableFilterComposer,
          $$LocalLabOrdersTableOrderingComposer,
          $$LocalLabOrdersTableAnnotationComposer,
          $$LocalLabOrdersTableCreateCompanionBuilder,
          $$LocalLabOrdersTableUpdateCompanionBuilder,
          (
            LocalLabOrder,
            BaseReferences<_$AppDatabase, $LocalLabOrdersTable, LocalLabOrder>,
          ),
          LocalLabOrder,
          PrefetchHooks Function()
        > {
  $$LocalLabOrdersTableTableManager(
    _$AppDatabase db,
    $LocalLabOrdersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalLabOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalLabOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalLabOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> localOnlyId = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String?> encounterId = const Value.absent(),
                Value<String?> panelId = const Value.absent(),
                Value<String?> testName = const Value.absent(),
                Value<String?> clinicalIndication = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> sampleType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> specimenCollectedAt = const Value.absent(),
                Value<DateTime?> specimenReceivedAt = const Value.absent(),
                Value<String?> orderedBy = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> orderedByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalLabOrdersCompanion(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterId: encounterId,
                panelId: panelId,
                testName: testName,
                clinicalIndication: clinicalIndication,
                priority: priority,
                sampleType: sampleType,
                status: status,
                specimenCollectedAt: specimenCollectedAt,
                specimenReceivedAt: specimenReceivedAt,
                orderedBy: orderedBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                orderedByName: orderedByName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> localOnlyId = const Value.absent(),
                required String patientId,
                Value<String?> encounterId = const Value.absent(),
                Value<String?> panelId = const Value.absent(),
                Value<String?> testName = const Value.absent(),
                Value<String?> clinicalIndication = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> sampleType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> specimenCollectedAt = const Value.absent(),
                Value<DateTime?> specimenReceivedAt = const Value.absent(),
                Value<String?> orderedBy = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> hasPendingChanges = const Value.absent(),
                Value<String?> patientFirstName = const Value.absent(),
                Value<String?> patientLastName = const Value.absent(),
                Value<String?> patientHospitalNo = const Value.absent(),
                Value<String?> orderedByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalLabOrdersCompanion.insert(
                id: id,
                localOnlyId: localOnlyId,
                patientId: patientId,
                encounterId: encounterId,
                panelId: panelId,
                testName: testName,
                clinicalIndication: clinicalIndication,
                priority: priority,
                sampleType: sampleType,
                status: status,
                specimenCollectedAt: specimenCollectedAt,
                specimenReceivedAt: specimenReceivedAt,
                orderedBy: orderedBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                hasPendingChanges: hasPendingChanges,
                patientFirstName: patientFirstName,
                patientLastName: patientLastName,
                patientHospitalNo: patientHospitalNo,
                orderedByName: orderedByName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalLabOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalLabOrdersTable,
      LocalLabOrder,
      $$LocalLabOrdersTableFilterComposer,
      $$LocalLabOrdersTableOrderingComposer,
      $$LocalLabOrdersTableAnnotationComposer,
      $$LocalLabOrdersTableCreateCompanionBuilder,
      $$LocalLabOrdersTableUpdateCompanionBuilder,
      (
        LocalLabOrder,
        BaseReferences<_$AppDatabase, $LocalLabOrdersTable, LocalLabOrder>,
      ),
      LocalLabOrder,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalPatientsTableTableManager get localPatients =>
      $$LocalPatientsTableTableManager(_db, _db.localPatients);
  $$PendingMutationsTableTableManager get pendingMutations =>
      $$PendingMutationsTableTableManager(_db, _db.pendingMutations);
  $$LocalQueueEntriesTableTableManager get localQueueEntries =>
      $$LocalQueueEntriesTableTableManager(_db, _db.localQueueEntries);
  $$LocalAppointmentsTableTableManager get localAppointments =>
      $$LocalAppointmentsTableTableManager(_db, _db.localAppointments);
  $$LocalAdmissionsTableTableManager get localAdmissions =>
      $$LocalAdmissionsTableTableManager(_db, _db.localAdmissions);
  $$LocalEmergencyRegistrationsTableTableManager
  get localEmergencyRegistrations =>
      $$LocalEmergencyRegistrationsTableTableManager(
        _db,
        _db.localEmergencyRegistrations,
      );
  $$LocalIcuAdmissionsTableTableManager get localIcuAdmissions =>
      $$LocalIcuAdmissionsTableTableManager(_db, _db.localIcuAdmissions);
  $$LocalIcuObservationsTableTableManager get localIcuObservations =>
      $$LocalIcuObservationsTableTableManager(_db, _db.localIcuObservations);
  $$LocalInfusionsTableTableManager get localInfusions =>
      $$LocalInfusionsTableTableManager(_db, _db.localInfusions);
  $$LocalEncountersTableTableManager get localEncounters =>
      $$LocalEncountersTableTableManager(_db, _db.localEncounters);
  $$LocalVitalsTableTableManager get localVitals =>
      $$LocalVitalsTableTableManager(_db, _db.localVitals);
  $$LocalLabOrdersTableTableManager get localLabOrders =>
      $$LocalLabOrdersTableTableManager(_db, _db.localLabOrders);
}

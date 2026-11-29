// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_routine.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetUserRoutineCollection on Isar {
  IsarCollection<UserRoutine> get userRoutines => this.collection();
}

const UserRoutineSchema = CollectionSchema(
  name: r'UserRoutine',
  id: -4641794337344755995,
  properties: {
    r'dayOfWeek': PropertySchema(
      id: 0,
      name: r'dayOfWeek',
      type: IsarType.long,
    ),
    r'endTimeInMinutes': PropertySchema(
      id: 1,
      name: r'endTimeInMinutes',
      type: IsarType.long,
    ),
    r'startTimeInMinutes': PropertySchema(
      id: 2,
      name: r'startTimeInMinutes',
      type: IsarType.long,
    ),
    r'timeString': PropertySchema(
      id: 3,
      name: r'timeString',
      type: IsarType.string,
    ),
    r'title': PropertySchema(
      id: 4,
      name: r'title',
      type: IsarType.string,
    )
  },
  estimateSize: _userRoutineEstimateSize,
  serialize: _userRoutineSerialize,
  deserialize: _userRoutineDeserialize,
  deserializeProp: _userRoutineDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _userRoutineGetId,
  getLinks: _userRoutineGetLinks,
  attach: _userRoutineAttach,
  version: '3.1.0+1',
);

int _userRoutineEstimateSize(
  UserRoutine object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.timeString.length * 3;
  {
    final value = object.title;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _userRoutineSerialize(
  UserRoutine object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.dayOfWeek);
  writer.writeLong(offsets[1], object.endTimeInMinutes);
  writer.writeLong(offsets[2], object.startTimeInMinutes);
  writer.writeString(offsets[3], object.timeString);
  writer.writeString(offsets[4], object.title);
}

UserRoutine _userRoutineDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = UserRoutine(
    dayOfWeek: reader.readLongOrNull(offsets[0]),
    endTimeInMinutes: reader.readLongOrNull(offsets[1]),
    startTimeInMinutes: reader.readLongOrNull(offsets[2]),
    title: reader.readStringOrNull(offsets[4]),
  );
  object.id = id;
  return object;
}

P _userRoutineDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _userRoutineGetId(UserRoutine object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _userRoutineGetLinks(UserRoutine object) {
  return [];
}

void _userRoutineAttach(
    IsarCollection<dynamic> col, Id id, UserRoutine object) {
  object.id = id;
}

extension UserRoutineQueryWhereSort
    on QueryBuilder<UserRoutine, UserRoutine, QWhere> {
  QueryBuilder<UserRoutine, UserRoutine, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension UserRoutineQueryWhere
    on QueryBuilder<UserRoutine, UserRoutine, QWhereClause> {
  QueryBuilder<UserRoutine, UserRoutine, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension UserRoutineQueryFilter
    on QueryBuilder<UserRoutine, UserRoutine, QFilterCondition> {
  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      dayOfWeekIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'dayOfWeek',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      dayOfWeekIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'dayOfWeek',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      dayOfWeekEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dayOfWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      dayOfWeekGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dayOfWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      dayOfWeekLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dayOfWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      dayOfWeekBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dayOfWeek',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      endTimeInMinutesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'endTimeInMinutes',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      endTimeInMinutesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'endTimeInMinutes',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      endTimeInMinutesEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'endTimeInMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      endTimeInMinutesGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'endTimeInMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      endTimeInMinutesLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'endTimeInMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      endTimeInMinutesBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'endTimeInMinutes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      startTimeInMinutesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'startTimeInMinutes',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      startTimeInMinutesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'startTimeInMinutes',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      startTimeInMinutesEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startTimeInMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      startTimeInMinutesGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startTimeInMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      startTimeInMinutesLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startTimeInMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      startTimeInMinutesBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startTimeInMinutes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timeString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timeString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timeString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timeString',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'timeString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'timeString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'timeString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'timeString',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timeString',
        value: '',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      timeStringIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'timeString',
        value: '',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      titleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      titleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'title',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition> titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }
}

extension UserRoutineQueryObject
    on QueryBuilder<UserRoutine, UserRoutine, QFilterCondition> {}

extension UserRoutineQueryLinks
    on QueryBuilder<UserRoutine, UserRoutine, QFilterCondition> {}

extension UserRoutineQuerySortBy
    on QueryBuilder<UserRoutine, UserRoutine, QSortBy> {
  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> sortByDayOfWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayOfWeek', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> sortByDayOfWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayOfWeek', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      sortByEndTimeInMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTimeInMinutes', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      sortByEndTimeInMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTimeInMinutes', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      sortByStartTimeInMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTimeInMinutes', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      sortByStartTimeInMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTimeInMinutes', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> sortByTimeString() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeString', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> sortByTimeStringDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeString', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension UserRoutineQuerySortThenBy
    on QueryBuilder<UserRoutine, UserRoutine, QSortThenBy> {
  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenByDayOfWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayOfWeek', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenByDayOfWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayOfWeek', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      thenByEndTimeInMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTimeInMinutes', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      thenByEndTimeInMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTimeInMinutes', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      thenByStartTimeInMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTimeInMinutes', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy>
      thenByStartTimeInMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTimeInMinutes', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenByTimeString() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeString', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenByTimeStringDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeString', Sort.desc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension UserRoutineQueryWhereDistinct
    on QueryBuilder<UserRoutine, UserRoutine, QDistinct> {
  QueryBuilder<UserRoutine, UserRoutine, QDistinct> distinctByDayOfWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dayOfWeek');
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QDistinct>
      distinctByEndTimeInMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'endTimeInMinutes');
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QDistinct>
      distinctByStartTimeInMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startTimeInMinutes');
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QDistinct> distinctByTimeString(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timeString', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserRoutine, UserRoutine, QDistinct> distinctByTitle(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }
}

extension UserRoutineQueryProperty
    on QueryBuilder<UserRoutine, UserRoutine, QQueryProperty> {
  QueryBuilder<UserRoutine, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<UserRoutine, int?, QQueryOperations> dayOfWeekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dayOfWeek');
    });
  }

  QueryBuilder<UserRoutine, int?, QQueryOperations> endTimeInMinutesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'endTimeInMinutes');
    });
  }

  QueryBuilder<UserRoutine, int?, QQueryOperations>
      startTimeInMinutesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startTimeInMinutes');
    });
  }

  QueryBuilder<UserRoutine, String, QQueryOperations> timeStringProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timeString');
    });
  }

  QueryBuilder<UserRoutine, String?, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }
}

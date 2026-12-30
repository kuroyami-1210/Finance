import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/theme/defaults.dart';
import '../domain/transaction_type.dart';
import '../domain/wallet.dart';
import 'default_categories.dart';

part 'database.g.dart';

@DataClassName('CategoryRecord')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  IntColumn get type => intEnum<TransactionType>()();
  TextColumn get iconKey => text()();
  IntColumn get colorValue => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('TransactionRecord')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get type => intEnum<TransactionType>()();
  TextColumn get wallet =>
      textEnum<Wallet>().withDefault(const Constant('balance'))();
  TextColumn get kind =>
      textEnum<TransactionKind>().withDefault(const Constant('regular'))();
  IntColumn get adminFee => integer().withDefault(const Constant(0))();
  IntColumn get amount => integer()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  DateTimeColumn get date => dateTime()();

  /// Tanggal transaksi dalam format `yyyy-MM-dd` agar pengelompokan per hari
  /// tidak terpengaruh oleh zona waktu.
  TextColumn get dayKey => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('AppPreferencesRecord')
class AppPreferences extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get languageCode => text().withDefault(const Constant('id'))();
  IntColumn get themeSeed =>
      integer().withDefault(const Constant(0xFF0E6F5C))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Categories, Transactions, AppPreferences])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedDefaults();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(appPreferences);
        await into(appPreferences).insert(
          const AppPreferencesCompanion(themeSeed: Value(defaultThemeSeed)),
        );
        await customStatement('DROP TABLE IF EXISTS app_settings');
      }
      if (from < 3) {
        await m.addColumn(transactions, transactions.wallet);
        await m.addColumn(transactions, transactions.kind);
        await m.addColumn(transactions, transactions.adminFee);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedDefaults() async {
    await batch((batch) {
      batch.insertAll(categories, [
        for (final category in defaultCategories)
          CategoriesCompanion.insert(
            name: category.name,
            type: category.type,
            iconKey: category.iconKey,
            colorValue: category.colorValue,
            sortOrder: Value(category.sortOrder),
          ),
      ]);
    });
    await into(
      appPreferences,
    ).insert(const AppPreferencesCompanion(themeSeed: Value(defaultThemeSeed)));
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'finance.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

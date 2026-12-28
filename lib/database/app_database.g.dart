// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ClientesTable extends Clientes with TableInfo<$ClientesTable, Cliente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefoneMeta = const VerificationMeta(
    'telefone',
  );
  @override
  late final GeneratedColumn<String> telefone = GeneratedColumn<String>(
    'telefone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cpfMeta = const VerificationMeta('cpf');
  @override
  late final GeneratedColumn<String> cpf = GeneratedColumn<String>(
    'cpf',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nome, telefone, cpf];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cliente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('telefone')) {
      context.handle(
        _telefoneMeta,
        telefone.isAcceptableOrUnknown(data['telefone']!, _telefoneMeta),
      );
    } else if (isInserting) {
      context.missing(_telefoneMeta);
    }
    if (data.containsKey('cpf')) {
      context.handle(
        _cpfMeta,
        cpf.isAcceptableOrUnknown(data['cpf']!, _cpfMeta),
      );
    } else if (isInserting) {
      context.missing(_cpfMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cliente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cliente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      telefone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefone'],
      )!,
      cpf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cpf'],
      )!,
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class Cliente extends DataClass implements Insertable<Cliente> {
  final int id;
  final String nome;
  final String telefone;
  final String cpf;
  const Cliente({
    required this.id,
    required this.nome,
    required this.telefone,
    required this.cpf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['telefone'] = Variable<String>(telefone);
    map['cpf'] = Variable<String>(cpf);
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
      id: Value(id),
      nome: Value(nome),
      telefone: Value(telefone),
      cpf: Value(cpf),
    );
  }

  factory Cliente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cliente(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      telefone: serializer.fromJson<String>(json['telefone']),
      cpf: serializer.fromJson<String>(json['cpf']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'telefone': serializer.toJson<String>(telefone),
      'cpf': serializer.toJson<String>(cpf),
    };
  }

  Cliente copyWith({int? id, String? nome, String? telefone, String? cpf}) =>
      Cliente(
        id: id ?? this.id,
        nome: nome ?? this.nome,
        telefone: telefone ?? this.telefone,
        cpf: cpf ?? this.cpf,
      );
  Cliente copyWithCompanion(ClientesCompanion data) {
    return Cliente(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      telefone: data.telefone.present ? data.telefone.value : this.telefone,
      cpf: data.cpf.present ? data.cpf.value : this.cpf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cliente(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('cpf: $cpf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, telefone, cpf);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cliente &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.telefone == this.telefone &&
          other.cpf == this.cpf);
}

class ClientesCompanion extends UpdateCompanion<Cliente> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> telefone;
  final Value<String> cpf;
  const ClientesCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.telefone = const Value.absent(),
    this.cpf = const Value.absent(),
  });
  ClientesCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String telefone,
    required String cpf,
  }) : nome = Value(nome),
       telefone = Value(telefone),
       cpf = Value(cpf);
  static Insertable<Cliente> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? telefone,
    Expression<String>? cpf,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (telefone != null) 'telefone': telefone,
      if (cpf != null) 'cpf': cpf,
    });
  }

  ClientesCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? telefone,
    Value<String>? cpf,
  }) {
    return ClientesCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      telefone: telefone ?? this.telefone,
      cpf: cpf ?? this.cpf,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (telefone.present) {
      map['telefone'] = Variable<String>(telefone.value);
    }
    if (cpf.present) {
      map['cpf'] = Variable<String>(cpf.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('cpf: $cpf')
          ..write(')'))
        .toString();
  }
}

class $AparelhosTable extends Aparelhos
    with TableInfo<$AparelhosTable, Aparelho> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AparelhosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<int> clienteId = GeneratedColumn<int>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id)',
    ),
  );
  static const VerificationMeta _modeloMeta = const VerificationMeta('modelo');
  @override
  late final GeneratedColumn<String> modelo = GeneratedColumn<String>(
    'modelo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _corMeta = const VerificationMeta('cor');
  @override
  late final GeneratedColumn<String> cor = GeneratedColumn<String>(
    'cor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _armazenamentoMeta = const VerificationMeta(
    'armazenamento',
  );
  @override
  late final GeneratedColumn<String> armazenamento = GeneratedColumn<String>(
    'armazenamento',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imeiMeta = const VerificationMeta('imei');
  @override
  late final GeneratedColumn<String> imei = GeneratedColumn<String>(
    'imei',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clienteId,
    modelo,
    cor,
    armazenamento,
    imei,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'aparelhos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Aparelho> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('modelo')) {
      context.handle(
        _modeloMeta,
        modelo.isAcceptableOrUnknown(data['modelo']!, _modeloMeta),
      );
    } else if (isInserting) {
      context.missing(_modeloMeta);
    }
    if (data.containsKey('cor')) {
      context.handle(
        _corMeta,
        cor.isAcceptableOrUnknown(data['cor']!, _corMeta),
      );
    } else if (isInserting) {
      context.missing(_corMeta);
    }
    if (data.containsKey('armazenamento')) {
      context.handle(
        _armazenamentoMeta,
        armazenamento.isAcceptableOrUnknown(
          data['armazenamento']!,
          _armazenamentoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_armazenamentoMeta);
    }
    if (data.containsKey('imei')) {
      context.handle(
        _imeiMeta,
        imei.isAcceptableOrUnknown(data['imei']!, _imeiMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {clienteId, imei},
  ];
  @override
  Aparelho map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Aparelho(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cliente_id'],
      )!,
      modelo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modelo'],
      )!,
      cor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cor'],
      )!,
      armazenamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}armazenamento'],
      )!,
      imei: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imei'],
      ),
    );
  }

  @override
  $AparelhosTable createAlias(String alias) {
    return $AparelhosTable(attachedDatabase, alias);
  }
}

class Aparelho extends DataClass implements Insertable<Aparelho> {
  final int id;
  final int clienteId;
  final String modelo;
  final String cor;
  final String armazenamento;
  final String? imei;
  const Aparelho({
    required this.id,
    required this.clienteId,
    required this.modelo,
    required this.cor,
    required this.armazenamento,
    this.imei,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cliente_id'] = Variable<int>(clienteId);
    map['modelo'] = Variable<String>(modelo);
    map['cor'] = Variable<String>(cor);
    map['armazenamento'] = Variable<String>(armazenamento);
    if (!nullToAbsent || imei != null) {
      map['imei'] = Variable<String>(imei);
    }
    return map;
  }

  AparelhosCompanion toCompanion(bool nullToAbsent) {
    return AparelhosCompanion(
      id: Value(id),
      clienteId: Value(clienteId),
      modelo: Value(modelo),
      cor: Value(cor),
      armazenamento: Value(armazenamento),
      imei: imei == null && nullToAbsent ? const Value.absent() : Value(imei),
    );
  }

  factory Aparelho.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Aparelho(
      id: serializer.fromJson<int>(json['id']),
      clienteId: serializer.fromJson<int>(json['clienteId']),
      modelo: serializer.fromJson<String>(json['modelo']),
      cor: serializer.fromJson<String>(json['cor']),
      armazenamento: serializer.fromJson<String>(json['armazenamento']),
      imei: serializer.fromJson<String?>(json['imei']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clienteId': serializer.toJson<int>(clienteId),
      'modelo': serializer.toJson<String>(modelo),
      'cor': serializer.toJson<String>(cor),
      'armazenamento': serializer.toJson<String>(armazenamento),
      'imei': serializer.toJson<String?>(imei),
    };
  }

  Aparelho copyWith({
    int? id,
    int? clienteId,
    String? modelo,
    String? cor,
    String? armazenamento,
    Value<String?> imei = const Value.absent(),
  }) => Aparelho(
    id: id ?? this.id,
    clienteId: clienteId ?? this.clienteId,
    modelo: modelo ?? this.modelo,
    cor: cor ?? this.cor,
    armazenamento: armazenamento ?? this.armazenamento,
    imei: imei.present ? imei.value : this.imei,
  );
  Aparelho copyWithCompanion(AparelhosCompanion data) {
    return Aparelho(
      id: data.id.present ? data.id.value : this.id,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      modelo: data.modelo.present ? data.modelo.value : this.modelo,
      cor: data.cor.present ? data.cor.value : this.cor,
      armazenamento: data.armazenamento.present
          ? data.armazenamento.value
          : this.armazenamento,
      imei: data.imei.present ? data.imei.value : this.imei,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Aparelho(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('modelo: $modelo, ')
          ..write('cor: $cor, ')
          ..write('armazenamento: $armazenamento, ')
          ..write('imei: $imei')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, clienteId, modelo, cor, armazenamento, imei);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Aparelho &&
          other.id == this.id &&
          other.clienteId == this.clienteId &&
          other.modelo == this.modelo &&
          other.cor == this.cor &&
          other.armazenamento == this.armazenamento &&
          other.imei == this.imei);
}

class AparelhosCompanion extends UpdateCompanion<Aparelho> {
  final Value<int> id;
  final Value<int> clienteId;
  final Value<String> modelo;
  final Value<String> cor;
  final Value<String> armazenamento;
  final Value<String?> imei;
  const AparelhosCompanion({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.modelo = const Value.absent(),
    this.cor = const Value.absent(),
    this.armazenamento = const Value.absent(),
    this.imei = const Value.absent(),
  });
  AparelhosCompanion.insert({
    this.id = const Value.absent(),
    required int clienteId,
    required String modelo,
    required String cor,
    required String armazenamento,
    this.imei = const Value.absent(),
  }) : clienteId = Value(clienteId),
       modelo = Value(modelo),
       cor = Value(cor),
       armazenamento = Value(armazenamento);
  static Insertable<Aparelho> custom({
    Expression<int>? id,
    Expression<int>? clienteId,
    Expression<String>? modelo,
    Expression<String>? cor,
    Expression<String>? armazenamento,
    Expression<String>? imei,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clienteId != null) 'cliente_id': clienteId,
      if (modelo != null) 'modelo': modelo,
      if (cor != null) 'cor': cor,
      if (armazenamento != null) 'armazenamento': armazenamento,
      if (imei != null) 'imei': imei,
    });
  }

  AparelhosCompanion copyWith({
    Value<int>? id,
    Value<int>? clienteId,
    Value<String>? modelo,
    Value<String>? cor,
    Value<String>? armazenamento,
    Value<String?>? imei,
  }) {
    return AparelhosCompanion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      modelo: modelo ?? this.modelo,
      cor: cor ?? this.cor,
      armazenamento: armazenamento ?? this.armazenamento,
      imei: imei ?? this.imei,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<int>(clienteId.value);
    }
    if (modelo.present) {
      map['modelo'] = Variable<String>(modelo.value);
    }
    if (cor.present) {
      map['cor'] = Variable<String>(cor.value);
    }
    if (armazenamento.present) {
      map['armazenamento'] = Variable<String>(armazenamento.value);
    }
    if (imei.present) {
      map['imei'] = Variable<String>(imei.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AparelhosCompanion(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('modelo: $modelo, ')
          ..write('cor: $cor, ')
          ..write('armazenamento: $armazenamento, ')
          ..write('imei: $imei')
          ..write(')'))
        .toString();
  }
}

class $OrdensServicoTable extends OrdensServico
    with TableInfo<$OrdensServicoTable, OrdemDeServico> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdensServicoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _aparelhoIdMeta = const VerificationMeta(
    'aparelhoId',
  );
  @override
  late final GeneratedColumn<int> aparelhoId = GeneratedColumn<int>(
    'aparelho_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES aparelhos (id)',
    ),
  );
  static const VerificationMeta _tipoRegistroMeta = const VerificationMeta(
    'tipoRegistro',
  );
  @override
  late final GeneratedColumn<String> tipoRegistro = GeneratedColumn<String>(
    'tipo_registro',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataEntradaMeta = const VerificationMeta(
    'dataEntrada',
  );
  @override
  late final GeneratedColumn<DateTime> dataEntrada = GeneratedColumn<DateTime>(
    'data_entrada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senhaDesbloqueioMeta = const VerificationMeta(
    'senhaDesbloqueio',
  );
  @override
  late final GeneratedColumn<String> senhaDesbloqueio = GeneratedColumn<String>(
    'senha_desbloqueio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkDisplayMeta = const VerificationMeta(
    'checkDisplay',
  );
  @override
  late final GeneratedColumn<bool> checkDisplay = GeneratedColumn<bool>(
    'check_display',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("check_display" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _checkTouchMeta = const VerificationMeta(
    'checkTouch',
  );
  @override
  late final GeneratedColumn<bool> checkTouch = GeneratedColumn<bool>(
    'check_touch',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("check_touch" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deixouChipMeta = const VerificationMeta(
    'deixouChip',
  );
  @override
  late final GeneratedColumn<bool> deixouChip = GeneratedColumn<bool>(
    'deixou_chip',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deixou_chip" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deixouPeliculaMeta = const VerificationMeta(
    'deixouPelicula',
  );
  @override
  late final GeneratedColumn<bool> deixouPelicula = GeneratedColumn<bool>(
    'deixou_pelicula',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deixou_pelicula" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deixouCapinhaMeta = const VerificationMeta(
    'deixouCapinha',
  );
  @override
  late final GeneratedColumn<bool> deixouCapinha = GeneratedColumn<bool>(
    'deixou_capinha',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deixou_capinha" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _problemaRelatadoMeta = const VerificationMeta(
    'problemaRelatado',
  );
  @override
  late final GeneratedColumn<String> problemaRelatado = GeneratedColumn<String>(
    'problema_relatado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servicoExecutadoMeta = const VerificationMeta(
    'servicoExecutado',
  );
  @override
  late final GeneratedColumn<String> servicoExecutado = GeneratedColumn<String>(
    'servico_executado',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valorCentavosMeta = const VerificationMeta(
    'valorCentavos',
  );
  @override
  late final GeneratedColumn<int> valorCentavos = GeneratedColumn<int>(
    'valor_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    aparelhoId,
    tipoRegistro,
    dataEntrada,
    senhaDesbloqueio,
    checkDisplay,
    checkTouch,
    deixouChip,
    deixouPelicula,
    deixouCapinha,
    problemaRelatado,
    servicoExecutado,
    valorCentavos,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ordens_servico';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrdemDeServico> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('aparelho_id')) {
      context.handle(
        _aparelhoIdMeta,
        aparelhoId.isAcceptableOrUnknown(data['aparelho_id']!, _aparelhoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_aparelhoIdMeta);
    }
    if (data.containsKey('tipo_registro')) {
      context.handle(
        _tipoRegistroMeta,
        tipoRegistro.isAcceptableOrUnknown(
          data['tipo_registro']!,
          _tipoRegistroMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tipoRegistroMeta);
    }
    if (data.containsKey('data_entrada')) {
      context.handle(
        _dataEntradaMeta,
        dataEntrada.isAcceptableOrUnknown(
          data['data_entrada']!,
          _dataEntradaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataEntradaMeta);
    }
    if (data.containsKey('senha_desbloqueio')) {
      context.handle(
        _senhaDesbloqueioMeta,
        senhaDesbloqueio.isAcceptableOrUnknown(
          data['senha_desbloqueio']!,
          _senhaDesbloqueioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_senhaDesbloqueioMeta);
    }
    if (data.containsKey('check_display')) {
      context.handle(
        _checkDisplayMeta,
        checkDisplay.isAcceptableOrUnknown(
          data['check_display']!,
          _checkDisplayMeta,
        ),
      );
    }
    if (data.containsKey('check_touch')) {
      context.handle(
        _checkTouchMeta,
        checkTouch.isAcceptableOrUnknown(data['check_touch']!, _checkTouchMeta),
      );
    }
    if (data.containsKey('deixou_chip')) {
      context.handle(
        _deixouChipMeta,
        deixouChip.isAcceptableOrUnknown(data['deixou_chip']!, _deixouChipMeta),
      );
    }
    if (data.containsKey('deixou_pelicula')) {
      context.handle(
        _deixouPeliculaMeta,
        deixouPelicula.isAcceptableOrUnknown(
          data['deixou_pelicula']!,
          _deixouPeliculaMeta,
        ),
      );
    }
    if (data.containsKey('deixou_capinha')) {
      context.handle(
        _deixouCapinhaMeta,
        deixouCapinha.isAcceptableOrUnknown(
          data['deixou_capinha']!,
          _deixouCapinhaMeta,
        ),
      );
    }
    if (data.containsKey('problema_relatado')) {
      context.handle(
        _problemaRelatadoMeta,
        problemaRelatado.isAcceptableOrUnknown(
          data['problema_relatado']!,
          _problemaRelatadoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_problemaRelatadoMeta);
    }
    if (data.containsKey('servico_executado')) {
      context.handle(
        _servicoExecutadoMeta,
        servicoExecutado.isAcceptableOrUnknown(
          data['servico_executado']!,
          _servicoExecutadoMeta,
        ),
      );
    }
    if (data.containsKey('valor_centavos')) {
      context.handle(
        _valorCentavosMeta,
        valorCentavos.isAcceptableOrUnknown(
          data['valor_centavos']!,
          _valorCentavosMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrdemDeServico map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrdemDeServico(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      aparelhoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}aparelho_id'],
      )!,
      tipoRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_registro'],
      )!,
      dataEntrada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_entrada'],
      )!,
      senhaDesbloqueio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senha_desbloqueio'],
      )!,
      checkDisplay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_display'],
      )!,
      checkTouch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_touch'],
      )!,
      deixouChip: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deixou_chip'],
      )!,
      deixouPelicula: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deixou_pelicula'],
      )!,
      deixouCapinha: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deixou_capinha'],
      )!,
      problemaRelatado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problema_relatado'],
      )!,
      servicoExecutado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}servico_executado'],
      ),
      valorCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_centavos'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $OrdensServicoTable createAlias(String alias) {
    return $OrdensServicoTable(attachedDatabase, alias);
  }
}

class OrdemDeServico extends DataClass implements Insertable<OrdemDeServico> {
  final int id;
  final int aparelhoId;
  final String tipoRegistro;
  final DateTime dataEntrada;
  final String senhaDesbloqueio;
  final bool checkDisplay;
  final bool checkTouch;
  final bool deixouChip;
  final bool deixouPelicula;
  final bool deixouCapinha;
  final String problemaRelatado;
  final String? servicoExecutado;
  final int? valorCentavos;
  final String status;
  const OrdemDeServico({
    required this.id,
    required this.aparelhoId,
    required this.tipoRegistro,
    required this.dataEntrada,
    required this.senhaDesbloqueio,
    required this.checkDisplay,
    required this.checkTouch,
    required this.deixouChip,
    required this.deixouPelicula,
    required this.deixouCapinha,
    required this.problemaRelatado,
    this.servicoExecutado,
    this.valorCentavos,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['aparelho_id'] = Variable<int>(aparelhoId);
    map['tipo_registro'] = Variable<String>(tipoRegistro);
    map['data_entrada'] = Variable<DateTime>(dataEntrada);
    map['senha_desbloqueio'] = Variable<String>(senhaDesbloqueio);
    map['check_display'] = Variable<bool>(checkDisplay);
    map['check_touch'] = Variable<bool>(checkTouch);
    map['deixou_chip'] = Variable<bool>(deixouChip);
    map['deixou_pelicula'] = Variable<bool>(deixouPelicula);
    map['deixou_capinha'] = Variable<bool>(deixouCapinha);
    map['problema_relatado'] = Variable<String>(problemaRelatado);
    if (!nullToAbsent || servicoExecutado != null) {
      map['servico_executado'] = Variable<String>(servicoExecutado);
    }
    if (!nullToAbsent || valorCentavos != null) {
      map['valor_centavos'] = Variable<int>(valorCentavos);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  OrdensServicoCompanion toCompanion(bool nullToAbsent) {
    return OrdensServicoCompanion(
      id: Value(id),
      aparelhoId: Value(aparelhoId),
      tipoRegistro: Value(tipoRegistro),
      dataEntrada: Value(dataEntrada),
      senhaDesbloqueio: Value(senhaDesbloqueio),
      checkDisplay: Value(checkDisplay),
      checkTouch: Value(checkTouch),
      deixouChip: Value(deixouChip),
      deixouPelicula: Value(deixouPelicula),
      deixouCapinha: Value(deixouCapinha),
      problemaRelatado: Value(problemaRelatado),
      servicoExecutado: servicoExecutado == null && nullToAbsent
          ? const Value.absent()
          : Value(servicoExecutado),
      valorCentavos: valorCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(valorCentavos),
      status: Value(status),
    );
  }

  factory OrdemDeServico.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrdemDeServico(
      id: serializer.fromJson<int>(json['id']),
      aparelhoId: serializer.fromJson<int>(json['aparelhoId']),
      tipoRegistro: serializer.fromJson<String>(json['tipoRegistro']),
      dataEntrada: serializer.fromJson<DateTime>(json['dataEntrada']),
      senhaDesbloqueio: serializer.fromJson<String>(json['senhaDesbloqueio']),
      checkDisplay: serializer.fromJson<bool>(json['checkDisplay']),
      checkTouch: serializer.fromJson<bool>(json['checkTouch']),
      deixouChip: serializer.fromJson<bool>(json['deixouChip']),
      deixouPelicula: serializer.fromJson<bool>(json['deixouPelicula']),
      deixouCapinha: serializer.fromJson<bool>(json['deixouCapinha']),
      problemaRelatado: serializer.fromJson<String>(json['problemaRelatado']),
      servicoExecutado: serializer.fromJson<String?>(json['servicoExecutado']),
      valorCentavos: serializer.fromJson<int?>(json['valorCentavos']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'aparelhoId': serializer.toJson<int>(aparelhoId),
      'tipoRegistro': serializer.toJson<String>(tipoRegistro),
      'dataEntrada': serializer.toJson<DateTime>(dataEntrada),
      'senhaDesbloqueio': serializer.toJson<String>(senhaDesbloqueio),
      'checkDisplay': serializer.toJson<bool>(checkDisplay),
      'checkTouch': serializer.toJson<bool>(checkTouch),
      'deixouChip': serializer.toJson<bool>(deixouChip),
      'deixouPelicula': serializer.toJson<bool>(deixouPelicula),
      'deixouCapinha': serializer.toJson<bool>(deixouCapinha),
      'problemaRelatado': serializer.toJson<String>(problemaRelatado),
      'servicoExecutado': serializer.toJson<String?>(servicoExecutado),
      'valorCentavos': serializer.toJson<int?>(valorCentavos),
      'status': serializer.toJson<String>(status),
    };
  }

  OrdemDeServico copyWith({
    int? id,
    int? aparelhoId,
    String? tipoRegistro,
    DateTime? dataEntrada,
    String? senhaDesbloqueio,
    bool? checkDisplay,
    bool? checkTouch,
    bool? deixouChip,
    bool? deixouPelicula,
    bool? deixouCapinha,
    String? problemaRelatado,
    Value<String?> servicoExecutado = const Value.absent(),
    Value<int?> valorCentavos = const Value.absent(),
    String? status,
  }) => OrdemDeServico(
    id: id ?? this.id,
    aparelhoId: aparelhoId ?? this.aparelhoId,
    tipoRegistro: tipoRegistro ?? this.tipoRegistro,
    dataEntrada: dataEntrada ?? this.dataEntrada,
    senhaDesbloqueio: senhaDesbloqueio ?? this.senhaDesbloqueio,
    checkDisplay: checkDisplay ?? this.checkDisplay,
    checkTouch: checkTouch ?? this.checkTouch,
    deixouChip: deixouChip ?? this.deixouChip,
    deixouPelicula: deixouPelicula ?? this.deixouPelicula,
    deixouCapinha: deixouCapinha ?? this.deixouCapinha,
    problemaRelatado: problemaRelatado ?? this.problemaRelatado,
    servicoExecutado: servicoExecutado.present
        ? servicoExecutado.value
        : this.servicoExecutado,
    valorCentavos: valorCentavos.present
        ? valorCentavos.value
        : this.valorCentavos,
    status: status ?? this.status,
  );
  OrdemDeServico copyWithCompanion(OrdensServicoCompanion data) {
    return OrdemDeServico(
      id: data.id.present ? data.id.value : this.id,
      aparelhoId: data.aparelhoId.present
          ? data.aparelhoId.value
          : this.aparelhoId,
      tipoRegistro: data.tipoRegistro.present
          ? data.tipoRegistro.value
          : this.tipoRegistro,
      dataEntrada: data.dataEntrada.present
          ? data.dataEntrada.value
          : this.dataEntrada,
      senhaDesbloqueio: data.senhaDesbloqueio.present
          ? data.senhaDesbloqueio.value
          : this.senhaDesbloqueio,
      checkDisplay: data.checkDisplay.present
          ? data.checkDisplay.value
          : this.checkDisplay,
      checkTouch: data.checkTouch.present
          ? data.checkTouch.value
          : this.checkTouch,
      deixouChip: data.deixouChip.present
          ? data.deixouChip.value
          : this.deixouChip,
      deixouPelicula: data.deixouPelicula.present
          ? data.deixouPelicula.value
          : this.deixouPelicula,
      deixouCapinha: data.deixouCapinha.present
          ? data.deixouCapinha.value
          : this.deixouCapinha,
      problemaRelatado: data.problemaRelatado.present
          ? data.problemaRelatado.value
          : this.problemaRelatado,
      servicoExecutado: data.servicoExecutado.present
          ? data.servicoExecutado.value
          : this.servicoExecutado,
      valorCentavos: data.valorCentavos.present
          ? data.valorCentavos.value
          : this.valorCentavos,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrdemDeServico(')
          ..write('id: $id, ')
          ..write('aparelhoId: $aparelhoId, ')
          ..write('tipoRegistro: $tipoRegistro, ')
          ..write('dataEntrada: $dataEntrada, ')
          ..write('senhaDesbloqueio: $senhaDesbloqueio, ')
          ..write('checkDisplay: $checkDisplay, ')
          ..write('checkTouch: $checkTouch, ')
          ..write('deixouChip: $deixouChip, ')
          ..write('deixouPelicula: $deixouPelicula, ')
          ..write('deixouCapinha: $deixouCapinha, ')
          ..write('problemaRelatado: $problemaRelatado, ')
          ..write('servicoExecutado: $servicoExecutado, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    aparelhoId,
    tipoRegistro,
    dataEntrada,
    senhaDesbloqueio,
    checkDisplay,
    checkTouch,
    deixouChip,
    deixouPelicula,
    deixouCapinha,
    problemaRelatado,
    servicoExecutado,
    valorCentavos,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrdemDeServico &&
          other.id == this.id &&
          other.aparelhoId == this.aparelhoId &&
          other.tipoRegistro == this.tipoRegistro &&
          other.dataEntrada == this.dataEntrada &&
          other.senhaDesbloqueio == this.senhaDesbloqueio &&
          other.checkDisplay == this.checkDisplay &&
          other.checkTouch == this.checkTouch &&
          other.deixouChip == this.deixouChip &&
          other.deixouPelicula == this.deixouPelicula &&
          other.deixouCapinha == this.deixouCapinha &&
          other.problemaRelatado == this.problemaRelatado &&
          other.servicoExecutado == this.servicoExecutado &&
          other.valorCentavos == this.valorCentavos &&
          other.status == this.status);
}

class OrdensServicoCompanion extends UpdateCompanion<OrdemDeServico> {
  final Value<int> id;
  final Value<int> aparelhoId;
  final Value<String> tipoRegistro;
  final Value<DateTime> dataEntrada;
  final Value<String> senhaDesbloqueio;
  final Value<bool> checkDisplay;
  final Value<bool> checkTouch;
  final Value<bool> deixouChip;
  final Value<bool> deixouPelicula;
  final Value<bool> deixouCapinha;
  final Value<String> problemaRelatado;
  final Value<String?> servicoExecutado;
  final Value<int?> valorCentavos;
  final Value<String> status;
  const OrdensServicoCompanion({
    this.id = const Value.absent(),
    this.aparelhoId = const Value.absent(),
    this.tipoRegistro = const Value.absent(),
    this.dataEntrada = const Value.absent(),
    this.senhaDesbloqueio = const Value.absent(),
    this.checkDisplay = const Value.absent(),
    this.checkTouch = const Value.absent(),
    this.deixouChip = const Value.absent(),
    this.deixouPelicula = const Value.absent(),
    this.deixouCapinha = const Value.absent(),
    this.problemaRelatado = const Value.absent(),
    this.servicoExecutado = const Value.absent(),
    this.valorCentavos = const Value.absent(),
    this.status = const Value.absent(),
  });
  OrdensServicoCompanion.insert({
    this.id = const Value.absent(),
    required int aparelhoId,
    required String tipoRegistro,
    required DateTime dataEntrada,
    required String senhaDesbloqueio,
    this.checkDisplay = const Value.absent(),
    this.checkTouch = const Value.absent(),
    this.deixouChip = const Value.absent(),
    this.deixouPelicula = const Value.absent(),
    this.deixouCapinha = const Value.absent(),
    required String problemaRelatado,
    this.servicoExecutado = const Value.absent(),
    this.valorCentavos = const Value.absent(),
    required String status,
  }) : aparelhoId = Value(aparelhoId),
       tipoRegistro = Value(tipoRegistro),
       dataEntrada = Value(dataEntrada),
       senhaDesbloqueio = Value(senhaDesbloqueio),
       problemaRelatado = Value(problemaRelatado),
       status = Value(status);
  static Insertable<OrdemDeServico> custom({
    Expression<int>? id,
    Expression<int>? aparelhoId,
    Expression<String>? tipoRegistro,
    Expression<DateTime>? dataEntrada,
    Expression<String>? senhaDesbloqueio,
    Expression<bool>? checkDisplay,
    Expression<bool>? checkTouch,
    Expression<bool>? deixouChip,
    Expression<bool>? deixouPelicula,
    Expression<bool>? deixouCapinha,
    Expression<String>? problemaRelatado,
    Expression<String>? servicoExecutado,
    Expression<int>? valorCentavos,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (aparelhoId != null) 'aparelho_id': aparelhoId,
      if (tipoRegistro != null) 'tipo_registro': tipoRegistro,
      if (dataEntrada != null) 'data_entrada': dataEntrada,
      if (senhaDesbloqueio != null) 'senha_desbloqueio': senhaDesbloqueio,
      if (checkDisplay != null) 'check_display': checkDisplay,
      if (checkTouch != null) 'check_touch': checkTouch,
      if (deixouChip != null) 'deixou_chip': deixouChip,
      if (deixouPelicula != null) 'deixou_pelicula': deixouPelicula,
      if (deixouCapinha != null) 'deixou_capinha': deixouCapinha,
      if (problemaRelatado != null) 'problema_relatado': problemaRelatado,
      if (servicoExecutado != null) 'servico_executado': servicoExecutado,
      if (valorCentavos != null) 'valor_centavos': valorCentavos,
      if (status != null) 'status': status,
    });
  }

  OrdensServicoCompanion copyWith({
    Value<int>? id,
    Value<int>? aparelhoId,
    Value<String>? tipoRegistro,
    Value<DateTime>? dataEntrada,
    Value<String>? senhaDesbloqueio,
    Value<bool>? checkDisplay,
    Value<bool>? checkTouch,
    Value<bool>? deixouChip,
    Value<bool>? deixouPelicula,
    Value<bool>? deixouCapinha,
    Value<String>? problemaRelatado,
    Value<String?>? servicoExecutado,
    Value<int?>? valorCentavos,
    Value<String>? status,
  }) {
    return OrdensServicoCompanion(
      id: id ?? this.id,
      aparelhoId: aparelhoId ?? this.aparelhoId,
      tipoRegistro: tipoRegistro ?? this.tipoRegistro,
      dataEntrada: dataEntrada ?? this.dataEntrada,
      senhaDesbloqueio: senhaDesbloqueio ?? this.senhaDesbloqueio,
      checkDisplay: checkDisplay ?? this.checkDisplay,
      checkTouch: checkTouch ?? this.checkTouch,
      deixouChip: deixouChip ?? this.deixouChip,
      deixouPelicula: deixouPelicula ?? this.deixouPelicula,
      deixouCapinha: deixouCapinha ?? this.deixouCapinha,
      problemaRelatado: problemaRelatado ?? this.problemaRelatado,
      servicoExecutado: servicoExecutado ?? this.servicoExecutado,
      valorCentavos: valorCentavos ?? this.valorCentavos,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (aparelhoId.present) {
      map['aparelho_id'] = Variable<int>(aparelhoId.value);
    }
    if (tipoRegistro.present) {
      map['tipo_registro'] = Variable<String>(tipoRegistro.value);
    }
    if (dataEntrada.present) {
      map['data_entrada'] = Variable<DateTime>(dataEntrada.value);
    }
    if (senhaDesbloqueio.present) {
      map['senha_desbloqueio'] = Variable<String>(senhaDesbloqueio.value);
    }
    if (checkDisplay.present) {
      map['check_display'] = Variable<bool>(checkDisplay.value);
    }
    if (checkTouch.present) {
      map['check_touch'] = Variable<bool>(checkTouch.value);
    }
    if (deixouChip.present) {
      map['deixou_chip'] = Variable<bool>(deixouChip.value);
    }
    if (deixouPelicula.present) {
      map['deixou_pelicula'] = Variable<bool>(deixouPelicula.value);
    }
    if (deixouCapinha.present) {
      map['deixou_capinha'] = Variable<bool>(deixouCapinha.value);
    }
    if (problemaRelatado.present) {
      map['problema_relatado'] = Variable<String>(problemaRelatado.value);
    }
    if (servicoExecutado.present) {
      map['servico_executado'] = Variable<String>(servicoExecutado.value);
    }
    if (valorCentavos.present) {
      map['valor_centavos'] = Variable<int>(valorCentavos.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdensServicoCompanion(')
          ..write('id: $id, ')
          ..write('aparelhoId: $aparelhoId, ')
          ..write('tipoRegistro: $tipoRegistro, ')
          ..write('dataEntrada: $dataEntrada, ')
          ..write('senhaDesbloqueio: $senhaDesbloqueio, ')
          ..write('checkDisplay: $checkDisplay, ')
          ..write('checkTouch: $checkTouch, ')
          ..write('deixouChip: $deixouChip, ')
          ..write('deixouPelicula: $deixouPelicula, ')
          ..write('deixouCapinha: $deixouCapinha, ')
          ..write('problemaRelatado: $problemaRelatado, ')
          ..write('servicoExecutado: $servicoExecutado, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $AprovacoesTable extends Aprovacoes
    with TableInfo<$AprovacoesTable, Aprovacao> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AprovacoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ordemIdMeta = const VerificationMeta(
    'ordemId',
  );
  @override
  late final GeneratedColumn<int> ordemId = GeneratedColumn<int>(
    'ordem_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ordens_servico (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<OrigemResposta, String> origem =
      GeneratedColumn<String>(
        'origem',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OrigemResposta>($AprovacoesTable.$converterorigem);
  static const VerificationMeta _aprovadoMeta = const VerificationMeta(
    'aprovado',
  );
  @override
  late final GeneratedColumn<bool> aprovado = GeneratedColumn<bool>(
    'aprovado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aprovado" IN (0, 1))',
    ),
  );
  static const VerificationMeta _servicoMeta = const VerificationMeta(
    'servico',
  );
  @override
  late final GeneratedColumn<String> servico = GeneratedColumn<String>(
    'servico',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorCentavosMeta = const VerificationMeta(
    'valorCentavos',
  );
  @override
  late final GeneratedColumn<int> valorCentavos = GeneratedColumn<int>(
    'valor_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataRespostaMeta = const VerificationMeta(
    'dataResposta',
  );
  @override
  late final GeneratedColumn<DateTime> dataResposta = GeneratedColumn<DateTime>(
    'data_resposta',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ordemId,
    origem,
    aprovado,
    servico,
    valorCentavos,
    dataResposta,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'aprovacoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Aprovacao> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ordem_id')) {
      context.handle(
        _ordemIdMeta,
        ordemId.isAcceptableOrUnknown(data['ordem_id']!, _ordemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemIdMeta);
    }
    if (data.containsKey('aprovado')) {
      context.handle(
        _aprovadoMeta,
        aprovado.isAcceptableOrUnknown(data['aprovado']!, _aprovadoMeta),
      );
    } else if (isInserting) {
      context.missing(_aprovadoMeta);
    }
    if (data.containsKey('servico')) {
      context.handle(
        _servicoMeta,
        servico.isAcceptableOrUnknown(data['servico']!, _servicoMeta),
      );
    } else if (isInserting) {
      context.missing(_servicoMeta);
    }
    if (data.containsKey('valor_centavos')) {
      context.handle(
        _valorCentavosMeta,
        valorCentavos.isAcceptableOrUnknown(
          data['valor_centavos']!,
          _valorCentavosMeta,
        ),
      );
    }
    if (data.containsKey('data_resposta')) {
      context.handle(
        _dataRespostaMeta,
        dataResposta.isAcceptableOrUnknown(
          data['data_resposta']!,
          _dataRespostaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataRespostaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Aprovacao map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Aprovacao(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ordemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem_id'],
      )!,
      origem: $AprovacoesTable.$converterorigem.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origem'],
        )!,
      ),
      aprovado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aprovado'],
      )!,
      servico: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}servico'],
      )!,
      valorCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_centavos'],
      ),
      dataResposta: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_resposta'],
      )!,
    );
  }

  @override
  $AprovacoesTable createAlias(String alias) {
    return $AprovacoesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OrigemResposta, String, String> $converterorigem =
      const EnumNameConverter<OrigemResposta>(OrigemResposta.values);
}

class Aprovacao extends DataClass implements Insertable<Aprovacao> {
  final int id;
  final int ordemId;
  final OrigemResposta origem;
  final bool aprovado;
  final String servico;
  final int? valorCentavos;
  final DateTime dataResposta;
  const Aprovacao({
    required this.id,
    required this.ordemId,
    required this.origem,
    required this.aprovado,
    required this.servico,
    this.valorCentavos,
    required this.dataResposta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ordem_id'] = Variable<int>(ordemId);
    {
      map['origem'] = Variable<String>(
        $AprovacoesTable.$converterorigem.toSql(origem),
      );
    }
    map['aprovado'] = Variable<bool>(aprovado);
    map['servico'] = Variable<String>(servico);
    if (!nullToAbsent || valorCentavos != null) {
      map['valor_centavos'] = Variable<int>(valorCentavos);
    }
    map['data_resposta'] = Variable<DateTime>(dataResposta);
    return map;
  }

  AprovacoesCompanion toCompanion(bool nullToAbsent) {
    return AprovacoesCompanion(
      id: Value(id),
      ordemId: Value(ordemId),
      origem: Value(origem),
      aprovado: Value(aprovado),
      servico: Value(servico),
      valorCentavos: valorCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(valorCentavos),
      dataResposta: Value(dataResposta),
    );
  }

  factory Aprovacao.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Aprovacao(
      id: serializer.fromJson<int>(json['id']),
      ordemId: serializer.fromJson<int>(json['ordemId']),
      origem: $AprovacoesTable.$converterorigem.fromJson(
        serializer.fromJson<String>(json['origem']),
      ),
      aprovado: serializer.fromJson<bool>(json['aprovado']),
      servico: serializer.fromJson<String>(json['servico']),
      valorCentavos: serializer.fromJson<int?>(json['valorCentavos']),
      dataResposta: serializer.fromJson<DateTime>(json['dataResposta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ordemId': serializer.toJson<int>(ordemId),
      'origem': serializer.toJson<String>(
        $AprovacoesTable.$converterorigem.toJson(origem),
      ),
      'aprovado': serializer.toJson<bool>(aprovado),
      'servico': serializer.toJson<String>(servico),
      'valorCentavos': serializer.toJson<int?>(valorCentavos),
      'dataResposta': serializer.toJson<DateTime>(dataResposta),
    };
  }

  Aprovacao copyWith({
    int? id,
    int? ordemId,
    OrigemResposta? origem,
    bool? aprovado,
    String? servico,
    Value<int?> valorCentavos = const Value.absent(),
    DateTime? dataResposta,
  }) => Aprovacao(
    id: id ?? this.id,
    ordemId: ordemId ?? this.ordemId,
    origem: origem ?? this.origem,
    aprovado: aprovado ?? this.aprovado,
    servico: servico ?? this.servico,
    valorCentavos: valorCentavos.present
        ? valorCentavos.value
        : this.valorCentavos,
    dataResposta: dataResposta ?? this.dataResposta,
  );
  Aprovacao copyWithCompanion(AprovacoesCompanion data) {
    return Aprovacao(
      id: data.id.present ? data.id.value : this.id,
      ordemId: data.ordemId.present ? data.ordemId.value : this.ordemId,
      origem: data.origem.present ? data.origem.value : this.origem,
      aprovado: data.aprovado.present ? data.aprovado.value : this.aprovado,
      servico: data.servico.present ? data.servico.value : this.servico,
      valorCentavos: data.valorCentavos.present
          ? data.valorCentavos.value
          : this.valorCentavos,
      dataResposta: data.dataResposta.present
          ? data.dataResposta.value
          : this.dataResposta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Aprovacao(')
          ..write('id: $id, ')
          ..write('ordemId: $ordemId, ')
          ..write('origem: $origem, ')
          ..write('aprovado: $aprovado, ')
          ..write('servico: $servico, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('dataResposta: $dataResposta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ordemId,
    origem,
    aprovado,
    servico,
    valorCentavos,
    dataResposta,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Aprovacao &&
          other.id == this.id &&
          other.ordemId == this.ordemId &&
          other.origem == this.origem &&
          other.aprovado == this.aprovado &&
          other.servico == this.servico &&
          other.valorCentavos == this.valorCentavos &&
          other.dataResposta == this.dataResposta);
}

class AprovacoesCompanion extends UpdateCompanion<Aprovacao> {
  final Value<int> id;
  final Value<int> ordemId;
  final Value<OrigemResposta> origem;
  final Value<bool> aprovado;
  final Value<String> servico;
  final Value<int?> valorCentavos;
  final Value<DateTime> dataResposta;
  const AprovacoesCompanion({
    this.id = const Value.absent(),
    this.ordemId = const Value.absent(),
    this.origem = const Value.absent(),
    this.aprovado = const Value.absent(),
    this.servico = const Value.absent(),
    this.valorCentavos = const Value.absent(),
    this.dataResposta = const Value.absent(),
  });
  AprovacoesCompanion.insert({
    this.id = const Value.absent(),
    required int ordemId,
    required OrigemResposta origem,
    required bool aprovado,
    required String servico,
    this.valorCentavos = const Value.absent(),
    required DateTime dataResposta,
  }) : ordemId = Value(ordemId),
       origem = Value(origem),
       aprovado = Value(aprovado),
       servico = Value(servico),
       dataResposta = Value(dataResposta);
  static Insertable<Aprovacao> custom({
    Expression<int>? id,
    Expression<int>? ordemId,
    Expression<String>? origem,
    Expression<bool>? aprovado,
    Expression<String>? servico,
    Expression<int>? valorCentavos,
    Expression<DateTime>? dataResposta,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ordemId != null) 'ordem_id': ordemId,
      if (origem != null) 'origem': origem,
      if (aprovado != null) 'aprovado': aprovado,
      if (servico != null) 'servico': servico,
      if (valorCentavos != null) 'valor_centavos': valorCentavos,
      if (dataResposta != null) 'data_resposta': dataResposta,
    });
  }

  AprovacoesCompanion copyWith({
    Value<int>? id,
    Value<int>? ordemId,
    Value<OrigemResposta>? origem,
    Value<bool>? aprovado,
    Value<String>? servico,
    Value<int?>? valorCentavos,
    Value<DateTime>? dataResposta,
  }) {
    return AprovacoesCompanion(
      id: id ?? this.id,
      ordemId: ordemId ?? this.ordemId,
      origem: origem ?? this.origem,
      aprovado: aprovado ?? this.aprovado,
      servico: servico ?? this.servico,
      valorCentavos: valorCentavos ?? this.valorCentavos,
      dataResposta: dataResposta ?? this.dataResposta,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ordemId.present) {
      map['ordem_id'] = Variable<int>(ordemId.value);
    }
    if (origem.present) {
      map['origem'] = Variable<String>(
        $AprovacoesTable.$converterorigem.toSql(origem.value),
      );
    }
    if (aprovado.present) {
      map['aprovado'] = Variable<bool>(aprovado.value);
    }
    if (servico.present) {
      map['servico'] = Variable<String>(servico.value);
    }
    if (valorCentavos.present) {
      map['valor_centavos'] = Variable<int>(valorCentavos.value);
    }
    if (dataResposta.present) {
      map['data_resposta'] = Variable<DateTime>(dataResposta.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AprovacoesCompanion(')
          ..write('id: $id, ')
          ..write('ordemId: $ordemId, ')
          ..write('origem: $origem, ')
          ..write('aprovado: $aprovado, ')
          ..write('servico: $servico, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('dataResposta: $dataResposta')
          ..write(')'))
        .toString();
  }
}

class $PagamentosTable extends Pagamentos
    with TableInfo<$PagamentosTable, Pagamento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagamentosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ordemIdMeta = const VerificationMeta(
    'ordemId',
  );
  @override
  late final GeneratedColumn<int> ordemId = GeneratedColumn<int>(
    'ordem_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ordens_servico (id)',
    ),
  );
  static const VerificationMeta _valorCentavosMeta = const VerificationMeta(
    'valorCentavos',
  );
  @override
  late final GeneratedColumn<int> valorCentavos = GeneratedColumn<int>(
    'valor_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FormaPagamento, String> forma =
      GeneratedColumn<String>(
        'forma',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FormaPagamento>($PagamentosTable.$converterforma);
  static const VerificationMeta _dataPagamentoMeta = const VerificationMeta(
    'dataPagamento',
  );
  @override
  late final GeneratedColumn<DateTime> dataPagamento =
      GeneratedColumn<DateTime>(
        'data_pagamento',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ordemId,
    valorCentavos,
    forma,
    dataPagamento,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagamentos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pagamento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ordem_id')) {
      context.handle(
        _ordemIdMeta,
        ordemId.isAcceptableOrUnknown(data['ordem_id']!, _ordemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemIdMeta);
    }
    if (data.containsKey('valor_centavos')) {
      context.handle(
        _valorCentavosMeta,
        valorCentavos.isAcceptableOrUnknown(
          data['valor_centavos']!,
          _valorCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_valorCentavosMeta);
    }
    if (data.containsKey('data_pagamento')) {
      context.handle(
        _dataPagamentoMeta,
        dataPagamento.isAcceptableOrUnknown(
          data['data_pagamento']!,
          _dataPagamentoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataPagamentoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pagamento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pagamento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ordemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem_id'],
      )!,
      valorCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_centavos'],
      )!,
      forma: $PagamentosTable.$converterforma.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}forma'],
        )!,
      ),
      dataPagamento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_pagamento'],
      )!,
    );
  }

  @override
  $PagamentosTable createAlias(String alias) {
    return $PagamentosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FormaPagamento, String, String> $converterforma =
      const EnumNameConverter<FormaPagamento>(FormaPagamento.values);
}

class Pagamento extends DataClass implements Insertable<Pagamento> {
  final int id;
  final int ordemId;
  final int valorCentavos;
  final FormaPagamento forma;
  final DateTime dataPagamento;
  const Pagamento({
    required this.id,
    required this.ordemId,
    required this.valorCentavos,
    required this.forma,
    required this.dataPagamento,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ordem_id'] = Variable<int>(ordemId);
    map['valor_centavos'] = Variable<int>(valorCentavos);
    {
      map['forma'] = Variable<String>(
        $PagamentosTable.$converterforma.toSql(forma),
      );
    }
    map['data_pagamento'] = Variable<DateTime>(dataPagamento);
    return map;
  }

  PagamentosCompanion toCompanion(bool nullToAbsent) {
    return PagamentosCompanion(
      id: Value(id),
      ordemId: Value(ordemId),
      valorCentavos: Value(valorCentavos),
      forma: Value(forma),
      dataPagamento: Value(dataPagamento),
    );
  }

  factory Pagamento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pagamento(
      id: serializer.fromJson<int>(json['id']),
      ordemId: serializer.fromJson<int>(json['ordemId']),
      valorCentavos: serializer.fromJson<int>(json['valorCentavos']),
      forma: $PagamentosTable.$converterforma.fromJson(
        serializer.fromJson<String>(json['forma']),
      ),
      dataPagamento: serializer.fromJson<DateTime>(json['dataPagamento']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ordemId': serializer.toJson<int>(ordemId),
      'valorCentavos': serializer.toJson<int>(valorCentavos),
      'forma': serializer.toJson<String>(
        $PagamentosTable.$converterforma.toJson(forma),
      ),
      'dataPagamento': serializer.toJson<DateTime>(dataPagamento),
    };
  }

  Pagamento copyWith({
    int? id,
    int? ordemId,
    int? valorCentavos,
    FormaPagamento? forma,
    DateTime? dataPagamento,
  }) => Pagamento(
    id: id ?? this.id,
    ordemId: ordemId ?? this.ordemId,
    valorCentavos: valorCentavos ?? this.valorCentavos,
    forma: forma ?? this.forma,
    dataPagamento: dataPagamento ?? this.dataPagamento,
  );
  Pagamento copyWithCompanion(PagamentosCompanion data) {
    return Pagamento(
      id: data.id.present ? data.id.value : this.id,
      ordemId: data.ordemId.present ? data.ordemId.value : this.ordemId,
      valorCentavos: data.valorCentavos.present
          ? data.valorCentavos.value
          : this.valorCentavos,
      forma: data.forma.present ? data.forma.value : this.forma,
      dataPagamento: data.dataPagamento.present
          ? data.dataPagamento.value
          : this.dataPagamento,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pagamento(')
          ..write('id: $id, ')
          ..write('ordemId: $ordemId, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('forma: $forma, ')
          ..write('dataPagamento: $dataPagamento')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ordemId, valorCentavos, forma, dataPagamento);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pagamento &&
          other.id == this.id &&
          other.ordemId == this.ordemId &&
          other.valorCentavos == this.valorCentavos &&
          other.forma == this.forma &&
          other.dataPagamento == this.dataPagamento);
}

class PagamentosCompanion extends UpdateCompanion<Pagamento> {
  final Value<int> id;
  final Value<int> ordemId;
  final Value<int> valorCentavos;
  final Value<FormaPagamento> forma;
  final Value<DateTime> dataPagamento;
  const PagamentosCompanion({
    this.id = const Value.absent(),
    this.ordemId = const Value.absent(),
    this.valorCentavos = const Value.absent(),
    this.forma = const Value.absent(),
    this.dataPagamento = const Value.absent(),
  });
  PagamentosCompanion.insert({
    this.id = const Value.absent(),
    required int ordemId,
    required int valorCentavos,
    required FormaPagamento forma,
    required DateTime dataPagamento,
  }) : ordemId = Value(ordemId),
       valorCentavos = Value(valorCentavos),
       forma = Value(forma),
       dataPagamento = Value(dataPagamento);
  static Insertable<Pagamento> custom({
    Expression<int>? id,
    Expression<int>? ordemId,
    Expression<int>? valorCentavos,
    Expression<String>? forma,
    Expression<DateTime>? dataPagamento,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ordemId != null) 'ordem_id': ordemId,
      if (valorCentavos != null) 'valor_centavos': valorCentavos,
      if (forma != null) 'forma': forma,
      if (dataPagamento != null) 'data_pagamento': dataPagamento,
    });
  }

  PagamentosCompanion copyWith({
    Value<int>? id,
    Value<int>? ordemId,
    Value<int>? valorCentavos,
    Value<FormaPagamento>? forma,
    Value<DateTime>? dataPagamento,
  }) {
    return PagamentosCompanion(
      id: id ?? this.id,
      ordemId: ordemId ?? this.ordemId,
      valorCentavos: valorCentavos ?? this.valorCentavos,
      forma: forma ?? this.forma,
      dataPagamento: dataPagamento ?? this.dataPagamento,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ordemId.present) {
      map['ordem_id'] = Variable<int>(ordemId.value);
    }
    if (valorCentavos.present) {
      map['valor_centavos'] = Variable<int>(valorCentavos.value);
    }
    if (forma.present) {
      map['forma'] = Variable<String>(
        $PagamentosTable.$converterforma.toSql(forma.value),
      );
    }
    if (dataPagamento.present) {
      map['data_pagamento'] = Variable<DateTime>(dataPagamento.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagamentosCompanion(')
          ..write('id: $id, ')
          ..write('ordemId: $ordemId, ')
          ..write('valorCentavos: $valorCentavos, ')
          ..write('forma: $forma, ')
          ..write('dataPagamento: $dataPagamento')
          ..write(')'))
        .toString();
  }
}

class $PerfisTable extends Perfis with TableInfo<$PerfisTable, Perfil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chaveMeta = const VerificationMeta('chave');
  @override
  late final GeneratedColumn<String> chave = GeneratedColumn<String>(
    'chave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _donoMeta = const VerificationMeta('dono');
  @override
  late final GeneratedColumn<bool> dono = GeneratedColumn<bool>(
    'dono',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dono" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _senhaResumoMeta = const VerificationMeta(
    'senhaResumo',
  );
  @override
  late final GeneratedColumn<String> senhaResumo = GeneratedColumn<String>(
    'senha_resumo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    chave,
    dono,
    ativo,
    senhaResumo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfis';
  @override
  VerificationContext validateIntegrity(
    Insertable<Perfil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('chave')) {
      context.handle(
        _chaveMeta,
        chave.isAcceptableOrUnknown(data['chave']!, _chaveMeta),
      );
    } else if (isInserting) {
      context.missing(_chaveMeta);
    }
    if (data.containsKey('dono')) {
      context.handle(
        _donoMeta,
        dono.isAcceptableOrUnknown(data['dono']!, _donoMeta),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('senha_resumo')) {
      context.handle(
        _senhaResumoMeta,
        senhaResumo.isAcceptableOrUnknown(
          data['senha_resumo']!,
          _senhaResumoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_senhaResumoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Perfil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Perfil(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      chave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave'],
      )!,
      dono: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dono'],
      )!,
      ativo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativo'],
      )!,
      senhaResumo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senha_resumo'],
      )!,
    );
  }

  @override
  $PerfisTable createAlias(String alias) {
    return $PerfisTable(attachedDatabase, alias);
  }
}

class Perfil extends DataClass implements Insertable<Perfil> {
  final int id;
  final String nome;
  final String chave;
  final bool dono;
  final bool ativo;
  final String senhaResumo;
  const Perfil({
    required this.id,
    required this.nome,
    required this.chave,
    required this.dono,
    required this.ativo,
    required this.senhaResumo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['chave'] = Variable<String>(chave);
    map['dono'] = Variable<bool>(dono);
    map['ativo'] = Variable<bool>(ativo);
    map['senha_resumo'] = Variable<String>(senhaResumo);
    return map;
  }

  PerfisCompanion toCompanion(bool nullToAbsent) {
    return PerfisCompanion(
      id: Value(id),
      nome: Value(nome),
      chave: Value(chave),
      dono: Value(dono),
      ativo: Value(ativo),
      senhaResumo: Value(senhaResumo),
    );
  }

  factory Perfil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Perfil(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      chave: serializer.fromJson<String>(json['chave']),
      dono: serializer.fromJson<bool>(json['dono']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      senhaResumo: serializer.fromJson<String>(json['senhaResumo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'chave': serializer.toJson<String>(chave),
      'dono': serializer.toJson<bool>(dono),
      'ativo': serializer.toJson<bool>(ativo),
      'senhaResumo': serializer.toJson<String>(senhaResumo),
    };
  }

  Perfil copyWith({
    int? id,
    String? nome,
    String? chave,
    bool? dono,
    bool? ativo,
    String? senhaResumo,
  }) => Perfil(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    chave: chave ?? this.chave,
    dono: dono ?? this.dono,
    ativo: ativo ?? this.ativo,
    senhaResumo: senhaResumo ?? this.senhaResumo,
  );
  Perfil copyWithCompanion(PerfisCompanion data) {
    return Perfil(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      chave: data.chave.present ? data.chave.value : this.chave,
      dono: data.dono.present ? data.dono.value : this.dono,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      senhaResumo: data.senhaResumo.present
          ? data.senhaResumo.value
          : this.senhaResumo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Perfil(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('chave: $chave, ')
          ..write('dono: $dono, ')
          ..write('ativo: $ativo, ')
          ..write('senhaResumo: $senhaResumo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, chave, dono, ativo, senhaResumo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Perfil &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.chave == this.chave &&
          other.dono == this.dono &&
          other.ativo == this.ativo &&
          other.senhaResumo == this.senhaResumo);
}

class PerfisCompanion extends UpdateCompanion<Perfil> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> chave;
  final Value<bool> dono;
  final Value<bool> ativo;
  final Value<String> senhaResumo;
  const PerfisCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.chave = const Value.absent(),
    this.dono = const Value.absent(),
    this.ativo = const Value.absent(),
    this.senhaResumo = const Value.absent(),
  });
  PerfisCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String chave,
    this.dono = const Value.absent(),
    this.ativo = const Value.absent(),
    required String senhaResumo,
  }) : nome = Value(nome),
       chave = Value(chave),
       senhaResumo = Value(senhaResumo);
  static Insertable<Perfil> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? chave,
    Expression<bool>? dono,
    Expression<bool>? ativo,
    Expression<String>? senhaResumo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (chave != null) 'chave': chave,
      if (dono != null) 'dono': dono,
      if (ativo != null) 'ativo': ativo,
      if (senhaResumo != null) 'senha_resumo': senhaResumo,
    });
  }

  PerfisCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? chave,
    Value<bool>? dono,
    Value<bool>? ativo,
    Value<String>? senhaResumo,
  }) {
    return PerfisCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      chave: chave ?? this.chave,
      dono: dono ?? this.dono,
      ativo: ativo ?? this.ativo,
      senhaResumo: senhaResumo ?? this.senhaResumo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (chave.present) {
      map['chave'] = Variable<String>(chave.value);
    }
    if (dono.present) {
      map['dono'] = Variable<bool>(dono.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (senhaResumo.present) {
      map['senha_resumo'] = Variable<String>(senhaResumo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfisCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('chave: $chave, ')
          ..write('dono: $dono, ')
          ..write('ativo: $ativo, ')
          ..write('senhaResumo: $senhaResumo')
          ..write(')'))
        .toString();
  }
}

class $AcessosTable extends Acessos with TableInfo<$AcessosTable, Acesso> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcessosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<int> perfilId = GeneratedColumn<int>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis (id)',
    ),
  );
  static const VerificationMeta _bilheteResumoMeta = const VerificationMeta(
    'bilheteResumo',
  );
  @override
  late final GeneratedColumn<String> bilheteResumo = GeneratedColumn<String>(
    'bilhete_resumo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _aparelhoMeta = const VerificationMeta(
    'aparelho',
  );
  @override
  late final GeneratedColumn<String> aparelho = GeneratedColumn<String>(
    'aparelho',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _desdeMeta = const VerificationMeta('desde');
  @override
  late final GeneratedColumn<DateTime> desde = GeneratedColumn<DateTime>(
    'desde',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    perfilId,
    bilheteResumo,
    aparelho,
    desde,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acessos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Acesso> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    }
    if (data.containsKey('bilhete_resumo')) {
      context.handle(
        _bilheteResumoMeta,
        bilheteResumo.isAcceptableOrUnknown(
          data['bilhete_resumo']!,
          _bilheteResumoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bilheteResumoMeta);
    }
    if (data.containsKey('aparelho')) {
      context.handle(
        _aparelhoMeta,
        aparelho.isAcceptableOrUnknown(data['aparelho']!, _aparelhoMeta),
      );
    } else if (isInserting) {
      context.missing(_aparelhoMeta);
    }
    if (data.containsKey('desde')) {
      context.handle(
        _desdeMeta,
        desde.isAcceptableOrUnknown(data['desde']!, _desdeMeta),
      );
    } else if (isInserting) {
      context.missing(_desdeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perfilId};
  @override
  Acesso map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Acesso(
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}perfil_id'],
      )!,
      bilheteResumo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bilhete_resumo'],
      )!,
      aparelho: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aparelho'],
      )!,
      desde: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}desde'],
      )!,
    );
  }

  @override
  $AcessosTable createAlias(String alias) {
    return $AcessosTable(attachedDatabase, alias);
  }
}

class Acesso extends DataClass implements Insertable<Acesso> {
  final int perfilId;
  final String bilheteResumo;
  final String aparelho;
  final DateTime desde;
  const Acesso({
    required this.perfilId,
    required this.bilheteResumo,
    required this.aparelho,
    required this.desde,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['perfil_id'] = Variable<int>(perfilId);
    map['bilhete_resumo'] = Variable<String>(bilheteResumo);
    map['aparelho'] = Variable<String>(aparelho);
    map['desde'] = Variable<DateTime>(desde);
    return map;
  }

  AcessosCompanion toCompanion(bool nullToAbsent) {
    return AcessosCompanion(
      perfilId: Value(perfilId),
      bilheteResumo: Value(bilheteResumo),
      aparelho: Value(aparelho),
      desde: Value(desde),
    );
  }

  factory Acesso.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Acesso(
      perfilId: serializer.fromJson<int>(json['perfilId']),
      bilheteResumo: serializer.fromJson<String>(json['bilheteResumo']),
      aparelho: serializer.fromJson<String>(json['aparelho']),
      desde: serializer.fromJson<DateTime>(json['desde']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'perfilId': serializer.toJson<int>(perfilId),
      'bilheteResumo': serializer.toJson<String>(bilheteResumo),
      'aparelho': serializer.toJson<String>(aparelho),
      'desde': serializer.toJson<DateTime>(desde),
    };
  }

  Acesso copyWith({
    int? perfilId,
    String? bilheteResumo,
    String? aparelho,
    DateTime? desde,
  }) => Acesso(
    perfilId: perfilId ?? this.perfilId,
    bilheteResumo: bilheteResumo ?? this.bilheteResumo,
    aparelho: aparelho ?? this.aparelho,
    desde: desde ?? this.desde,
  );
  Acesso copyWithCompanion(AcessosCompanion data) {
    return Acesso(
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      bilheteResumo: data.bilheteResumo.present
          ? data.bilheteResumo.value
          : this.bilheteResumo,
      aparelho: data.aparelho.present ? data.aparelho.value : this.aparelho,
      desde: data.desde.present ? data.desde.value : this.desde,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Acesso(')
          ..write('perfilId: $perfilId, ')
          ..write('bilheteResumo: $bilheteResumo, ')
          ..write('aparelho: $aparelho, ')
          ..write('desde: $desde')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(perfilId, bilheteResumo, aparelho, desde);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Acesso &&
          other.perfilId == this.perfilId &&
          other.bilheteResumo == this.bilheteResumo &&
          other.aparelho == this.aparelho &&
          other.desde == this.desde);
}

class AcessosCompanion extends UpdateCompanion<Acesso> {
  final Value<int> perfilId;
  final Value<String> bilheteResumo;
  final Value<String> aparelho;
  final Value<DateTime> desde;
  const AcessosCompanion({
    this.perfilId = const Value.absent(),
    this.bilheteResumo = const Value.absent(),
    this.aparelho = const Value.absent(),
    this.desde = const Value.absent(),
  });
  AcessosCompanion.insert({
    this.perfilId = const Value.absent(),
    required String bilheteResumo,
    required String aparelho,
    required DateTime desde,
  }) : bilheteResumo = Value(bilheteResumo),
       aparelho = Value(aparelho),
       desde = Value(desde);
  static Insertable<Acesso> custom({
    Expression<int>? perfilId,
    Expression<String>? bilheteResumo,
    Expression<String>? aparelho,
    Expression<DateTime>? desde,
  }) {
    return RawValuesInsertable({
      if (perfilId != null) 'perfil_id': perfilId,
      if (bilheteResumo != null) 'bilhete_resumo': bilheteResumo,
      if (aparelho != null) 'aparelho': aparelho,
      if (desde != null) 'desde': desde,
    });
  }

  AcessosCompanion copyWith({
    Value<int>? perfilId,
    Value<String>? bilheteResumo,
    Value<String>? aparelho,
    Value<DateTime>? desde,
  }) {
    return AcessosCompanion(
      perfilId: perfilId ?? this.perfilId,
      bilheteResumo: bilheteResumo ?? this.bilheteResumo,
      aparelho: aparelho ?? this.aparelho,
      desde: desde ?? this.desde,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (perfilId.present) {
      map['perfil_id'] = Variable<int>(perfilId.value);
    }
    if (bilheteResumo.present) {
      map['bilhete_resumo'] = Variable<String>(bilheteResumo.value);
    }
    if (aparelho.present) {
      map['aparelho'] = Variable<String>(aparelho.value);
    }
    if (desde.present) {
      map['desde'] = Variable<DateTime>(desde.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcessosCompanion(')
          ..write('perfilId: $perfilId, ')
          ..write('bilheteResumo: $bilheteResumo, ')
          ..write('aparelho: $aparelho, ')
          ..write('desde: $desde')
          ..write(')'))
        .toString();
  }
}

class $RegistrosTable extends Registros
    with TableInfo<$RegistrosTable, Registro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ordemIdMeta = const VerificationMeta(
    'ordemId',
  );
  @override
  late final GeneratedColumn<int> ordemId = GeneratedColumn<int>(
    'ordem_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<int> perfilId = GeneratedColumn<int>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis (id)',
    ),
  );
  static const VerificationMeta _acaoMeta = const VerificationMeta('acao');
  @override
  late final GeneratedColumn<String> acao = GeneratedColumn<String>(
    'acao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _soDonoMeta = const VerificationMeta('soDono');
  @override
  late final GeneratedColumn<bool> soDono = GeneratedColumn<bool>(
    'so_dono',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("so_dono" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _quandoMeta = const VerificationMeta('quando');
  @override
  late final GeneratedColumn<DateTime> quando = GeneratedColumn<DateTime>(
    'quando',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ordemId,
    perfilId,
    acao,
    soDono,
    quando,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registros';
  @override
  VerificationContext validateIntegrity(
    Insertable<Registro> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ordem_id')) {
      context.handle(
        _ordemIdMeta,
        ordemId.isAcceptableOrUnknown(data['ordem_id']!, _ordemIdMeta),
      );
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('acao')) {
      context.handle(
        _acaoMeta,
        acao.isAcceptableOrUnknown(data['acao']!, _acaoMeta),
      );
    } else if (isInserting) {
      context.missing(_acaoMeta);
    }
    if (data.containsKey('so_dono')) {
      context.handle(
        _soDonoMeta,
        soDono.isAcceptableOrUnknown(data['so_dono']!, _soDonoMeta),
      );
    }
    if (data.containsKey('quando')) {
      context.handle(
        _quandoMeta,
        quando.isAcceptableOrUnknown(data['quando']!, _quandoMeta),
      );
    } else if (isInserting) {
      context.missing(_quandoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Registro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Registro(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ordemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem_id'],
      ),
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}perfil_id'],
      )!,
      acao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acao'],
      )!,
      soDono: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}so_dono'],
      )!,
      quando: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}quando'],
      )!,
    );
  }

  @override
  $RegistrosTable createAlias(String alias) {
    return $RegistrosTable(attachedDatabase, alias);
  }
}

class Registro extends DataClass implements Insertable<Registro> {
  final int id;
  final int? ordemId;
  final int perfilId;
  final String acao;
  final bool soDono;
  final DateTime quando;
  const Registro({
    required this.id,
    this.ordemId,
    required this.perfilId,
    required this.acao,
    required this.soDono,
    required this.quando,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ordemId != null) {
      map['ordem_id'] = Variable<int>(ordemId);
    }
    map['perfil_id'] = Variable<int>(perfilId);
    map['acao'] = Variable<String>(acao);
    map['so_dono'] = Variable<bool>(soDono);
    map['quando'] = Variable<DateTime>(quando);
    return map;
  }

  RegistrosCompanion toCompanion(bool nullToAbsent) {
    return RegistrosCompanion(
      id: Value(id),
      ordemId: ordemId == null && nullToAbsent
          ? const Value.absent()
          : Value(ordemId),
      perfilId: Value(perfilId),
      acao: Value(acao),
      soDono: Value(soDono),
      quando: Value(quando),
    );
  }

  factory Registro.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Registro(
      id: serializer.fromJson<int>(json['id']),
      ordemId: serializer.fromJson<int?>(json['ordemId']),
      perfilId: serializer.fromJson<int>(json['perfilId']),
      acao: serializer.fromJson<String>(json['acao']),
      soDono: serializer.fromJson<bool>(json['soDono']),
      quando: serializer.fromJson<DateTime>(json['quando']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ordemId': serializer.toJson<int?>(ordemId),
      'perfilId': serializer.toJson<int>(perfilId),
      'acao': serializer.toJson<String>(acao),
      'soDono': serializer.toJson<bool>(soDono),
      'quando': serializer.toJson<DateTime>(quando),
    };
  }

  Registro copyWith({
    int? id,
    Value<int?> ordemId = const Value.absent(),
    int? perfilId,
    String? acao,
    bool? soDono,
    DateTime? quando,
  }) => Registro(
    id: id ?? this.id,
    ordemId: ordemId.present ? ordemId.value : this.ordemId,
    perfilId: perfilId ?? this.perfilId,
    acao: acao ?? this.acao,
    soDono: soDono ?? this.soDono,
    quando: quando ?? this.quando,
  );
  Registro copyWithCompanion(RegistrosCompanion data) {
    return Registro(
      id: data.id.present ? data.id.value : this.id,
      ordemId: data.ordemId.present ? data.ordemId.value : this.ordemId,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      acao: data.acao.present ? data.acao.value : this.acao,
      soDono: data.soDono.present ? data.soDono.value : this.soDono,
      quando: data.quando.present ? data.quando.value : this.quando,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Registro(')
          ..write('id: $id, ')
          ..write('ordemId: $ordemId, ')
          ..write('perfilId: $perfilId, ')
          ..write('acao: $acao, ')
          ..write('soDono: $soDono, ')
          ..write('quando: $quando')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ordemId, perfilId, acao, soDono, quando);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Registro &&
          other.id == this.id &&
          other.ordemId == this.ordemId &&
          other.perfilId == this.perfilId &&
          other.acao == this.acao &&
          other.soDono == this.soDono &&
          other.quando == this.quando);
}

class RegistrosCompanion extends UpdateCompanion<Registro> {
  final Value<int> id;
  final Value<int?> ordemId;
  final Value<int> perfilId;
  final Value<String> acao;
  final Value<bool> soDono;
  final Value<DateTime> quando;
  const RegistrosCompanion({
    this.id = const Value.absent(),
    this.ordemId = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.acao = const Value.absent(),
    this.soDono = const Value.absent(),
    this.quando = const Value.absent(),
  });
  RegistrosCompanion.insert({
    this.id = const Value.absent(),
    this.ordemId = const Value.absent(),
    required int perfilId,
    required String acao,
    this.soDono = const Value.absent(),
    required DateTime quando,
  }) : perfilId = Value(perfilId),
       acao = Value(acao),
       quando = Value(quando);
  static Insertable<Registro> custom({
    Expression<int>? id,
    Expression<int>? ordemId,
    Expression<int>? perfilId,
    Expression<String>? acao,
    Expression<bool>? soDono,
    Expression<DateTime>? quando,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ordemId != null) 'ordem_id': ordemId,
      if (perfilId != null) 'perfil_id': perfilId,
      if (acao != null) 'acao': acao,
      if (soDono != null) 'so_dono': soDono,
      if (quando != null) 'quando': quando,
    });
  }

  RegistrosCompanion copyWith({
    Value<int>? id,
    Value<int?>? ordemId,
    Value<int>? perfilId,
    Value<String>? acao,
    Value<bool>? soDono,
    Value<DateTime>? quando,
  }) {
    return RegistrosCompanion(
      id: id ?? this.id,
      ordemId: ordemId ?? this.ordemId,
      perfilId: perfilId ?? this.perfilId,
      acao: acao ?? this.acao,
      soDono: soDono ?? this.soDono,
      quando: quando ?? this.quando,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ordemId.present) {
      map['ordem_id'] = Variable<int>(ordemId.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<int>(perfilId.value);
    }
    if (acao.present) {
      map['acao'] = Variable<String>(acao.value);
    }
    if (soDono.present) {
      map['so_dono'] = Variable<bool>(soDono.value);
    }
    if (quando.present) {
      map['quando'] = Variable<DateTime>(quando.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosCompanion(')
          ..write('id: $id, ')
          ..write('ordemId: $ordemId, ')
          ..write('perfilId: $perfilId, ')
          ..write('acao: $acao, ')
          ..write('soDono: $soDono, ')
          ..write('quando: $quando')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $AparelhosTable aparelhos = $AparelhosTable(this);
  late final $OrdensServicoTable ordensServico = $OrdensServicoTable(this);
  late final $AprovacoesTable aprovacoes = $AprovacoesTable(this);
  late final $PagamentosTable pagamentos = $PagamentosTable(this);
  late final $PerfisTable perfis = $PerfisTable(this);
  late final $AcessosTable acessos = $AcessosTable(this);
  late final $RegistrosTable registros = $RegistrosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    clientes,
    aparelhos,
    ordensServico,
    aprovacoes,
    pagamentos,
    perfis,
    acessos,
    registros,
  ];
}

typedef $$ClientesTableCreateCompanionBuilder =
    ClientesCompanion Function({
      Value<int> id,
      required String nome,
      required String telefone,
      required String cpf,
    });
typedef $$ClientesTableUpdateCompanionBuilder =
    ClientesCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String> telefone,
      Value<String> cpf,
    });

final class $$ClientesTableReferences
    extends BaseReferences<_$AppDatabase, $ClientesTable, Cliente> {
  $$ClientesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AparelhosTable, List<Aparelho>>
  _aparelhosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aparelhos,
    aliasName: $_aliasNameGenerator(db.clientes.id, db.aparelhos.clienteId),
  );

  $$AparelhosTableProcessedTableManager get aparelhosRefs {
    final manager = $$AparelhosTableTableManager(
      $_db,
      $_db.aparelhos,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_aparelhosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClientesTableFilterComposer
    extends Composer<_$AppDatabase, $ClientesTable> {
  $$ClientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cpf => $composableBuilder(
    column: $table.cpf,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> aparelhosRefs(
    Expression<bool> Function($$AparelhosTableFilterComposer f) f,
  ) {
    final $$AparelhosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aparelhos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AparelhosTableFilterComposer(
            $db: $db,
            $table: $db.aparelhos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableOrderingComposer
    extends Composer<_$AppDatabase, $ClientesTable> {
  $$ClientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cpf => $composableBuilder(
    column: $table.cpf,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get telefone =>
      $composableBuilder(column: $table.telefone, builder: (column) => column);

  GeneratedColumn<String> get cpf =>
      $composableBuilder(column: $table.cpf, builder: (column) => column);

  Expression<T> aparelhosRefs<T extends Object>(
    Expression<T> Function($$AparelhosTableAnnotationComposer a) f,
  ) {
    final $$AparelhosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aparelhos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AparelhosTableAnnotationComposer(
            $db: $db,
            $table: $db.aparelhos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClientesTable,
          Cliente,
          $$ClientesTableFilterComposer,
          $$ClientesTableOrderingComposer,
          $$ClientesTableAnnotationComposer,
          $$ClientesTableCreateCompanionBuilder,
          $$ClientesTableUpdateCompanionBuilder,
          (Cliente, $$ClientesTableReferences),
          Cliente,
          PrefetchHooks Function({bool aparelhosRefs})
        > {
  $$ClientesTableTableManager(_$AppDatabase db, $ClientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> telefone = const Value.absent(),
                Value<String> cpf = const Value.absent(),
              }) => ClientesCompanion(
                id: id,
                nome: nome,
                telefone: telefone,
                cpf: cpf,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required String telefone,
                required String cpf,
              }) => ClientesCompanion.insert(
                id: id,
                nome: nome,
                telefone: telefone,
                cpf: cpf,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ClientesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({aparelhosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (aparelhosRefs) db.aparelhos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (aparelhosRefs)
                    await $_getPrefetchedData<
                      Cliente,
                      $ClientesTable,
                      Aparelho
                    >(
                      currentTable: table,
                      referencedTable: $$ClientesTableReferences
                          ._aparelhosRefsTable(db),
                      managerFromTypedResult: (p0) => $$ClientesTableReferences(
                        db,
                        table,
                        p0,
                      ).aparelhosRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.clienteId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ClientesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClientesTable,
      Cliente,
      $$ClientesTableFilterComposer,
      $$ClientesTableOrderingComposer,
      $$ClientesTableAnnotationComposer,
      $$ClientesTableCreateCompanionBuilder,
      $$ClientesTableUpdateCompanionBuilder,
      (Cliente, $$ClientesTableReferences),
      Cliente,
      PrefetchHooks Function({bool aparelhosRefs})
    >;
typedef $$AparelhosTableCreateCompanionBuilder =
    AparelhosCompanion Function({
      Value<int> id,
      required int clienteId,
      required String modelo,
      required String cor,
      required String armazenamento,
      Value<String?> imei,
    });
typedef $$AparelhosTableUpdateCompanionBuilder =
    AparelhosCompanion Function({
      Value<int> id,
      Value<int> clienteId,
      Value<String> modelo,
      Value<String> cor,
      Value<String> armazenamento,
      Value<String?> imei,
    });

final class $$AparelhosTableReferences
    extends BaseReferences<_$AppDatabase, $AparelhosTable, Aparelho> {
  $$AparelhosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientesTable _clienteIdTable(_$AppDatabase db) =>
      db.clientes.createAlias(
        $_aliasNameGenerator(db.aparelhos.clienteId, db.clientes.id),
      );

  $$ClientesTableProcessedTableManager get clienteId {
    final $_column = $_itemColumn<int>('cliente_id')!;

    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OrdensServicoTable, List<OrdemDeServico>>
  _ordensServicoRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ordensServico,
    aliasName: $_aliasNameGenerator(
      db.aparelhos.id,
      db.ordensServico.aparelhoId,
    ),
  );

  $$OrdensServicoTableProcessedTableManager get ordensServicoRefs {
    final manager = $$OrdensServicoTableTableManager(
      $_db,
      $_db.ordensServico,
    ).filter((f) => f.aparelhoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ordensServicoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AparelhosTableFilterComposer
    extends Composer<_$AppDatabase, $AparelhosTable> {
  $$AparelhosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelo => $composableBuilder(
    column: $table.modelo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get armazenamento => $composableBuilder(
    column: $table.armazenamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imei => $composableBuilder(
    column: $table.imei,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ordensServicoRefs(
    Expression<bool> Function($$OrdensServicoTableFilterComposer f) f,
  ) {
    final $$OrdensServicoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.aparelhoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableFilterComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AparelhosTableOrderingComposer
    extends Composer<_$AppDatabase, $AparelhosTable> {
  $$AparelhosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelo => $composableBuilder(
    column: $table.modelo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get armazenamento => $composableBuilder(
    column: $table.armazenamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imei => $composableBuilder(
    column: $table.imei,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AparelhosTableAnnotationComposer
    extends Composer<_$AppDatabase, $AparelhosTable> {
  $$AparelhosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get modelo =>
      $composableBuilder(column: $table.modelo, builder: (column) => column);

  GeneratedColumn<String> get cor =>
      $composableBuilder(column: $table.cor, builder: (column) => column);

  GeneratedColumn<String> get armazenamento => $composableBuilder(
    column: $table.armazenamento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imei =>
      $composableBuilder(column: $table.imei, builder: (column) => column);

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ordensServicoRefs<T extends Object>(
    Expression<T> Function($$OrdensServicoTableAnnotationComposer a) f,
  ) {
    final $$OrdensServicoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.aparelhoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableAnnotationComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AparelhosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AparelhosTable,
          Aparelho,
          $$AparelhosTableFilterComposer,
          $$AparelhosTableOrderingComposer,
          $$AparelhosTableAnnotationComposer,
          $$AparelhosTableCreateCompanionBuilder,
          $$AparelhosTableUpdateCompanionBuilder,
          (Aparelho, $$AparelhosTableReferences),
          Aparelho,
          PrefetchHooks Function({bool clienteId, bool ordensServicoRefs})
        > {
  $$AparelhosTableTableManager(_$AppDatabase db, $AparelhosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AparelhosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AparelhosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AparelhosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> clienteId = const Value.absent(),
                Value<String> modelo = const Value.absent(),
                Value<String> cor = const Value.absent(),
                Value<String> armazenamento = const Value.absent(),
                Value<String?> imei = const Value.absent(),
              }) => AparelhosCompanion(
                id: id,
                clienteId: clienteId,
                modelo: modelo,
                cor: cor,
                armazenamento: armazenamento,
                imei: imei,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int clienteId,
                required String modelo,
                required String cor,
                required String armazenamento,
                Value<String?> imei = const Value.absent(),
              }) => AparelhosCompanion.insert(
                id: id,
                clienteId: clienteId,
                modelo: modelo,
                cor: cor,
                armazenamento: armazenamento,
                imei: imei,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AparelhosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({clienteId = false, ordensServicoRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ordensServicoRefs) db.ordensServico,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (clienteId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.clienteId,
                                    referencedTable: $$AparelhosTableReferences
                                        ._clienteIdTable(db),
                                    referencedColumn: $$AparelhosTableReferences
                                        ._clienteIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ordensServicoRefs)
                        await $_getPrefetchedData<
                          Aparelho,
                          $AparelhosTable,
                          OrdemDeServico
                        >(
                          currentTable: table,
                          referencedTable: $$AparelhosTableReferences
                              ._ordensServicoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AparelhosTableReferences(
                                db,
                                table,
                                p0,
                              ).ordensServicoRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.aparelhoId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AparelhosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AparelhosTable,
      Aparelho,
      $$AparelhosTableFilterComposer,
      $$AparelhosTableOrderingComposer,
      $$AparelhosTableAnnotationComposer,
      $$AparelhosTableCreateCompanionBuilder,
      $$AparelhosTableUpdateCompanionBuilder,
      (Aparelho, $$AparelhosTableReferences),
      Aparelho,
      PrefetchHooks Function({bool clienteId, bool ordensServicoRefs})
    >;
typedef $$OrdensServicoTableCreateCompanionBuilder =
    OrdensServicoCompanion Function({
      Value<int> id,
      required int aparelhoId,
      required String tipoRegistro,
      required DateTime dataEntrada,
      required String senhaDesbloqueio,
      Value<bool> checkDisplay,
      Value<bool> checkTouch,
      Value<bool> deixouChip,
      Value<bool> deixouPelicula,
      Value<bool> deixouCapinha,
      required String problemaRelatado,
      Value<String?> servicoExecutado,
      Value<int?> valorCentavos,
      required String status,
    });
typedef $$OrdensServicoTableUpdateCompanionBuilder =
    OrdensServicoCompanion Function({
      Value<int> id,
      Value<int> aparelhoId,
      Value<String> tipoRegistro,
      Value<DateTime> dataEntrada,
      Value<String> senhaDesbloqueio,
      Value<bool> checkDisplay,
      Value<bool> checkTouch,
      Value<bool> deixouChip,
      Value<bool> deixouPelicula,
      Value<bool> deixouCapinha,
      Value<String> problemaRelatado,
      Value<String?> servicoExecutado,
      Value<int?> valorCentavos,
      Value<String> status,
    });

final class $$OrdensServicoTableReferences
    extends BaseReferences<_$AppDatabase, $OrdensServicoTable, OrdemDeServico> {
  $$OrdensServicoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AparelhosTable _aparelhoIdTable(_$AppDatabase db) =>
      db.aparelhos.createAlias(
        $_aliasNameGenerator(db.ordensServico.aparelhoId, db.aparelhos.id),
      );

  $$AparelhosTableProcessedTableManager get aparelhoId {
    final $_column = $_itemColumn<int>('aparelho_id')!;

    final manager = $$AparelhosTableTableManager(
      $_db,
      $_db.aparelhos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_aparelhoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AprovacoesTable, List<Aprovacao>>
  _aprovacoesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aprovacoes,
    aliasName: $_aliasNameGenerator(db.ordensServico.id, db.aprovacoes.ordemId),
  );

  $$AprovacoesTableProcessedTableManager get aprovacoesRefs {
    final manager = $$AprovacoesTableTableManager(
      $_db,
      $_db.aprovacoes,
    ).filter((f) => f.ordemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_aprovacoesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PagamentosTable, List<Pagamento>>
  _pagamentosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pagamentos,
    aliasName: $_aliasNameGenerator(db.ordensServico.id, db.pagamentos.ordemId),
  );

  $$PagamentosTableProcessedTableManager get pagamentosRefs {
    final manager = $$PagamentosTableTableManager(
      $_db,
      $_db.pagamentos,
    ).filter((f) => f.ordemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OrdensServicoTableFilterComposer
    extends Composer<_$AppDatabase, $OrdensServicoTable> {
  $$OrdensServicoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoRegistro => $composableBuilder(
    column: $table.tipoRegistro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataEntrada => $composableBuilder(
    column: $table.dataEntrada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senhaDesbloqueio => $composableBuilder(
    column: $table.senhaDesbloqueio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checkDisplay => $composableBuilder(
    column: $table.checkDisplay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checkTouch => $composableBuilder(
    column: $table.checkTouch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deixouChip => $composableBuilder(
    column: $table.deixouChip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deixouPelicula => $composableBuilder(
    column: $table.deixouPelicula,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deixouCapinha => $composableBuilder(
    column: $table.deixouCapinha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problemaRelatado => $composableBuilder(
    column: $table.problemaRelatado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get servicoExecutado => $composableBuilder(
    column: $table.servicoExecutado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$AparelhosTableFilterComposer get aparelhoId {
    final $$AparelhosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.aparelhoId,
      referencedTable: $db.aparelhos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AparelhosTableFilterComposer(
            $db: $db,
            $table: $db.aparelhos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> aprovacoesRefs(
    Expression<bool> Function($$AprovacoesTableFilterComposer f) f,
  ) {
    final $$AprovacoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aprovacoes,
      getReferencedColumn: (t) => t.ordemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AprovacoesTableFilterComposer(
            $db: $db,
            $table: $db.aprovacoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pagamentosRefs(
    Expression<bool> Function($$PagamentosTableFilterComposer f) f,
  ) {
    final $$PagamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagamentos,
      getReferencedColumn: (t) => t.ordemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosTableFilterComposer(
            $db: $db,
            $table: $db.pagamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrdensServicoTableOrderingComposer
    extends Composer<_$AppDatabase, $OrdensServicoTable> {
  $$OrdensServicoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoRegistro => $composableBuilder(
    column: $table.tipoRegistro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataEntrada => $composableBuilder(
    column: $table.dataEntrada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senhaDesbloqueio => $composableBuilder(
    column: $table.senhaDesbloqueio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checkDisplay => $composableBuilder(
    column: $table.checkDisplay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checkTouch => $composableBuilder(
    column: $table.checkTouch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deixouChip => $composableBuilder(
    column: $table.deixouChip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deixouPelicula => $composableBuilder(
    column: $table.deixouPelicula,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deixouCapinha => $composableBuilder(
    column: $table.deixouCapinha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problemaRelatado => $composableBuilder(
    column: $table.problemaRelatado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get servicoExecutado => $composableBuilder(
    column: $table.servicoExecutado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$AparelhosTableOrderingComposer get aparelhoId {
    final $$AparelhosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.aparelhoId,
      referencedTable: $db.aparelhos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AparelhosTableOrderingComposer(
            $db: $db,
            $table: $db.aparelhos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrdensServicoTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrdensServicoTable> {
  $$OrdensServicoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipoRegistro => $composableBuilder(
    column: $table.tipoRegistro,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dataEntrada => $composableBuilder(
    column: $table.dataEntrada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senhaDesbloqueio => $composableBuilder(
    column: $table.senhaDesbloqueio,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checkDisplay => $composableBuilder(
    column: $table.checkDisplay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checkTouch => $composableBuilder(
    column: $table.checkTouch,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deixouChip => $composableBuilder(
    column: $table.deixouChip,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deixouPelicula => $composableBuilder(
    column: $table.deixouPelicula,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deixouCapinha => $composableBuilder(
    column: $table.deixouCapinha,
    builder: (column) => column,
  );

  GeneratedColumn<String> get problemaRelatado => $composableBuilder(
    column: $table.problemaRelatado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get servicoExecutado => $composableBuilder(
    column: $table.servicoExecutado,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$AparelhosTableAnnotationComposer get aparelhoId {
    final $$AparelhosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.aparelhoId,
      referencedTable: $db.aparelhos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AparelhosTableAnnotationComposer(
            $db: $db,
            $table: $db.aparelhos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> aprovacoesRefs<T extends Object>(
    Expression<T> Function($$AprovacoesTableAnnotationComposer a) f,
  ) {
    final $$AprovacoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aprovacoes,
      getReferencedColumn: (t) => t.ordemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AprovacoesTableAnnotationComposer(
            $db: $db,
            $table: $db.aprovacoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pagamentosRefs<T extends Object>(
    Expression<T> Function($$PagamentosTableAnnotationComposer a) f,
  ) {
    final $$PagamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagamentos,
      getReferencedColumn: (t) => t.ordemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.pagamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrdensServicoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrdensServicoTable,
          OrdemDeServico,
          $$OrdensServicoTableFilterComposer,
          $$OrdensServicoTableOrderingComposer,
          $$OrdensServicoTableAnnotationComposer,
          $$OrdensServicoTableCreateCompanionBuilder,
          $$OrdensServicoTableUpdateCompanionBuilder,
          (OrdemDeServico, $$OrdensServicoTableReferences),
          OrdemDeServico,
          PrefetchHooks Function({
            bool aparelhoId,
            bool aprovacoesRefs,
            bool pagamentosRefs,
          })
        > {
  $$OrdensServicoTableTableManager(_$AppDatabase db, $OrdensServicoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrdensServicoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrdensServicoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrdensServicoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> aparelhoId = const Value.absent(),
                Value<String> tipoRegistro = const Value.absent(),
                Value<DateTime> dataEntrada = const Value.absent(),
                Value<String> senhaDesbloqueio = const Value.absent(),
                Value<bool> checkDisplay = const Value.absent(),
                Value<bool> checkTouch = const Value.absent(),
                Value<bool> deixouChip = const Value.absent(),
                Value<bool> deixouPelicula = const Value.absent(),
                Value<bool> deixouCapinha = const Value.absent(),
                Value<String> problemaRelatado = const Value.absent(),
                Value<String?> servicoExecutado = const Value.absent(),
                Value<int?> valorCentavos = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => OrdensServicoCompanion(
                id: id,
                aparelhoId: aparelhoId,
                tipoRegistro: tipoRegistro,
                dataEntrada: dataEntrada,
                senhaDesbloqueio: senhaDesbloqueio,
                checkDisplay: checkDisplay,
                checkTouch: checkTouch,
                deixouChip: deixouChip,
                deixouPelicula: deixouPelicula,
                deixouCapinha: deixouCapinha,
                problemaRelatado: problemaRelatado,
                servicoExecutado: servicoExecutado,
                valorCentavos: valorCentavos,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int aparelhoId,
                required String tipoRegistro,
                required DateTime dataEntrada,
                required String senhaDesbloqueio,
                Value<bool> checkDisplay = const Value.absent(),
                Value<bool> checkTouch = const Value.absent(),
                Value<bool> deixouChip = const Value.absent(),
                Value<bool> deixouPelicula = const Value.absent(),
                Value<bool> deixouCapinha = const Value.absent(),
                required String problemaRelatado,
                Value<String?> servicoExecutado = const Value.absent(),
                Value<int?> valorCentavos = const Value.absent(),
                required String status,
              }) => OrdensServicoCompanion.insert(
                id: id,
                aparelhoId: aparelhoId,
                tipoRegistro: tipoRegistro,
                dataEntrada: dataEntrada,
                senhaDesbloqueio: senhaDesbloqueio,
                checkDisplay: checkDisplay,
                checkTouch: checkTouch,
                deixouChip: deixouChip,
                deixouPelicula: deixouPelicula,
                deixouCapinha: deixouCapinha,
                problemaRelatado: problemaRelatado,
                servicoExecutado: servicoExecutado,
                valorCentavos: valorCentavos,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OrdensServicoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                aparelhoId = false,
                aprovacoesRefs = false,
                pagamentosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (aprovacoesRefs) db.aprovacoes,
                    if (pagamentosRefs) db.pagamentos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (aparelhoId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.aparelhoId,
                                    referencedTable:
                                        $$OrdensServicoTableReferences
                                            ._aparelhoIdTable(db),
                                    referencedColumn:
                                        $$OrdensServicoTableReferences
                                            ._aparelhoIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (aprovacoesRefs)
                        await $_getPrefetchedData<
                          OrdemDeServico,
                          $OrdensServicoTable,
                          Aprovacao
                        >(
                          currentTable: table,
                          referencedTable: $$OrdensServicoTableReferences
                              ._aprovacoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OrdensServicoTableReferences(
                                db,
                                table,
                                p0,
                              ).aprovacoesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ordemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (pagamentosRefs)
                        await $_getPrefetchedData<
                          OrdemDeServico,
                          $OrdensServicoTable,
                          Pagamento
                        >(
                          currentTable: table,
                          referencedTable: $$OrdensServicoTableReferences
                              ._pagamentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OrdensServicoTableReferences(
                                db,
                                table,
                                p0,
                              ).pagamentosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ordemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OrdensServicoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrdensServicoTable,
      OrdemDeServico,
      $$OrdensServicoTableFilterComposer,
      $$OrdensServicoTableOrderingComposer,
      $$OrdensServicoTableAnnotationComposer,
      $$OrdensServicoTableCreateCompanionBuilder,
      $$OrdensServicoTableUpdateCompanionBuilder,
      (OrdemDeServico, $$OrdensServicoTableReferences),
      OrdemDeServico,
      PrefetchHooks Function({
        bool aparelhoId,
        bool aprovacoesRefs,
        bool pagamentosRefs,
      })
    >;
typedef $$AprovacoesTableCreateCompanionBuilder =
    AprovacoesCompanion Function({
      Value<int> id,
      required int ordemId,
      required OrigemResposta origem,
      required bool aprovado,
      required String servico,
      Value<int?> valorCentavos,
      required DateTime dataResposta,
    });
typedef $$AprovacoesTableUpdateCompanionBuilder =
    AprovacoesCompanion Function({
      Value<int> id,
      Value<int> ordemId,
      Value<OrigemResposta> origem,
      Value<bool> aprovado,
      Value<String> servico,
      Value<int?> valorCentavos,
      Value<DateTime> dataResposta,
    });

final class $$AprovacoesTableReferences
    extends BaseReferences<_$AppDatabase, $AprovacoesTable, Aprovacao> {
  $$AprovacoesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrdensServicoTable _ordemIdTable(_$AppDatabase db) =>
      db.ordensServico.createAlias(
        $_aliasNameGenerator(db.aprovacoes.ordemId, db.ordensServico.id),
      );

  $$OrdensServicoTableProcessedTableManager get ordemId {
    final $_column = $_itemColumn<int>('ordem_id')!;

    final manager = $$OrdensServicoTableTableManager(
      $_db,
      $_db.ordensServico,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ordemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AprovacoesTableFilterComposer
    extends Composer<_$AppDatabase, $AprovacoesTable> {
  $$AprovacoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OrigemResposta, OrigemResposta, String>
  get origem => $composableBuilder(
    column: $table.origem,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get aprovado => $composableBuilder(
    column: $table.aprovado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get servico => $composableBuilder(
    column: $table.servico,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataResposta => $composableBuilder(
    column: $table.dataResposta,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdensServicoTableFilterComposer get ordemId {
    final $$OrdensServicoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ordemId,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableFilterComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AprovacoesTableOrderingComposer
    extends Composer<_$AppDatabase, $AprovacoesTable> {
  $$AprovacoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origem => $composableBuilder(
    column: $table.origem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aprovado => $composableBuilder(
    column: $table.aprovado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get servico => $composableBuilder(
    column: $table.servico,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataResposta => $composableBuilder(
    column: $table.dataResposta,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdensServicoTableOrderingComposer get ordemId {
    final $$OrdensServicoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ordemId,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableOrderingComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AprovacoesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AprovacoesTable> {
  $$AprovacoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OrigemResposta, String> get origem =>
      $composableBuilder(column: $table.origem, builder: (column) => column);

  GeneratedColumn<bool> get aprovado =>
      $composableBuilder(column: $table.aprovado, builder: (column) => column);

  GeneratedColumn<String> get servico =>
      $composableBuilder(column: $table.servico, builder: (column) => column);

  GeneratedColumn<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dataResposta => $composableBuilder(
    column: $table.dataResposta,
    builder: (column) => column,
  );

  $$OrdensServicoTableAnnotationComposer get ordemId {
    final $$OrdensServicoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ordemId,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableAnnotationComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AprovacoesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AprovacoesTable,
          Aprovacao,
          $$AprovacoesTableFilterComposer,
          $$AprovacoesTableOrderingComposer,
          $$AprovacoesTableAnnotationComposer,
          $$AprovacoesTableCreateCompanionBuilder,
          $$AprovacoesTableUpdateCompanionBuilder,
          (Aprovacao, $$AprovacoesTableReferences),
          Aprovacao,
          PrefetchHooks Function({bool ordemId})
        > {
  $$AprovacoesTableTableManager(_$AppDatabase db, $AprovacoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AprovacoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AprovacoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AprovacoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ordemId = const Value.absent(),
                Value<OrigemResposta> origem = const Value.absent(),
                Value<bool> aprovado = const Value.absent(),
                Value<String> servico = const Value.absent(),
                Value<int?> valorCentavos = const Value.absent(),
                Value<DateTime> dataResposta = const Value.absent(),
              }) => AprovacoesCompanion(
                id: id,
                ordemId: ordemId,
                origem: origem,
                aprovado: aprovado,
                servico: servico,
                valorCentavos: valorCentavos,
                dataResposta: dataResposta,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ordemId,
                required OrigemResposta origem,
                required bool aprovado,
                required String servico,
                Value<int?> valorCentavos = const Value.absent(),
                required DateTime dataResposta,
              }) => AprovacoesCompanion.insert(
                id: id,
                ordemId: ordemId,
                origem: origem,
                aprovado: aprovado,
                servico: servico,
                valorCentavos: valorCentavos,
                dataResposta: dataResposta,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AprovacoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ordemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ordemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ordemId,
                                referencedTable: $$AprovacoesTableReferences
                                    ._ordemIdTable(db),
                                referencedColumn: $$AprovacoesTableReferences
                                    ._ordemIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AprovacoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AprovacoesTable,
      Aprovacao,
      $$AprovacoesTableFilterComposer,
      $$AprovacoesTableOrderingComposer,
      $$AprovacoesTableAnnotationComposer,
      $$AprovacoesTableCreateCompanionBuilder,
      $$AprovacoesTableUpdateCompanionBuilder,
      (Aprovacao, $$AprovacoesTableReferences),
      Aprovacao,
      PrefetchHooks Function({bool ordemId})
    >;
typedef $$PagamentosTableCreateCompanionBuilder =
    PagamentosCompanion Function({
      Value<int> id,
      required int ordemId,
      required int valorCentavos,
      required FormaPagamento forma,
      required DateTime dataPagamento,
    });
typedef $$PagamentosTableUpdateCompanionBuilder =
    PagamentosCompanion Function({
      Value<int> id,
      Value<int> ordemId,
      Value<int> valorCentavos,
      Value<FormaPagamento> forma,
      Value<DateTime> dataPagamento,
    });

final class $$PagamentosTableReferences
    extends BaseReferences<_$AppDatabase, $PagamentosTable, Pagamento> {
  $$PagamentosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrdensServicoTable _ordemIdTable(_$AppDatabase db) =>
      db.ordensServico.createAlias(
        $_aliasNameGenerator(db.pagamentos.ordemId, db.ordensServico.id),
      );

  $$OrdensServicoTableProcessedTableManager get ordemId {
    final $_column = $_itemColumn<int>('ordem_id')!;

    final manager = $$OrdensServicoTableTableManager(
      $_db,
      $_db.ordensServico,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ordemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PagamentosTableFilterComposer
    extends Composer<_$AppDatabase, $PagamentosTable> {
  $$PagamentosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FormaPagamento, FormaPagamento, String>
  get forma => $composableBuilder(
    column: $table.forma,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get dataPagamento => $composableBuilder(
    column: $table.dataPagamento,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdensServicoTableFilterComposer get ordemId {
    final $$OrdensServicoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ordemId,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableFilterComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagamentosTableOrderingComposer
    extends Composer<_$AppDatabase, $PagamentosTable> {
  $$PagamentosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forma => $composableBuilder(
    column: $table.forma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataPagamento => $composableBuilder(
    column: $table.dataPagamento,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdensServicoTableOrderingComposer get ordemId {
    final $$OrdensServicoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ordemId,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableOrderingComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagamentosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PagamentosTable> {
  $$PagamentosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get valorCentavos => $composableBuilder(
    column: $table.valorCentavos,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<FormaPagamento, String> get forma =>
      $composableBuilder(column: $table.forma, builder: (column) => column);

  GeneratedColumn<DateTime> get dataPagamento => $composableBuilder(
    column: $table.dataPagamento,
    builder: (column) => column,
  );

  $$OrdensServicoTableAnnotationComposer get ordemId {
    final $$OrdensServicoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ordemId,
      referencedTable: $db.ordensServico,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdensServicoTableAnnotationComposer(
            $db: $db,
            $table: $db.ordensServico,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagamentosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PagamentosTable,
          Pagamento,
          $$PagamentosTableFilterComposer,
          $$PagamentosTableOrderingComposer,
          $$PagamentosTableAnnotationComposer,
          $$PagamentosTableCreateCompanionBuilder,
          $$PagamentosTableUpdateCompanionBuilder,
          (Pagamento, $$PagamentosTableReferences),
          Pagamento,
          PrefetchHooks Function({bool ordemId})
        > {
  $$PagamentosTableTableManager(_$AppDatabase db, $PagamentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagamentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagamentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagamentosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ordemId = const Value.absent(),
                Value<int> valorCentavos = const Value.absent(),
                Value<FormaPagamento> forma = const Value.absent(),
                Value<DateTime> dataPagamento = const Value.absent(),
              }) => PagamentosCompanion(
                id: id,
                ordemId: ordemId,
                valorCentavos: valorCentavos,
                forma: forma,
                dataPagamento: dataPagamento,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ordemId,
                required int valorCentavos,
                required FormaPagamento forma,
                required DateTime dataPagamento,
              }) => PagamentosCompanion.insert(
                id: id,
                ordemId: ordemId,
                valorCentavos: valorCentavos,
                forma: forma,
                dataPagamento: dataPagamento,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PagamentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ordemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ordemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ordemId,
                                referencedTable: $$PagamentosTableReferences
                                    ._ordemIdTable(db),
                                referencedColumn: $$PagamentosTableReferences
                                    ._ordemIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PagamentosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PagamentosTable,
      Pagamento,
      $$PagamentosTableFilterComposer,
      $$PagamentosTableOrderingComposer,
      $$PagamentosTableAnnotationComposer,
      $$PagamentosTableCreateCompanionBuilder,
      $$PagamentosTableUpdateCompanionBuilder,
      (Pagamento, $$PagamentosTableReferences),
      Pagamento,
      PrefetchHooks Function({bool ordemId})
    >;
typedef $$PerfisTableCreateCompanionBuilder =
    PerfisCompanion Function({
      Value<int> id,
      required String nome,
      required String chave,
      Value<bool> dono,
      Value<bool> ativo,
      required String senhaResumo,
    });
typedef $$PerfisTableUpdateCompanionBuilder =
    PerfisCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String> chave,
      Value<bool> dono,
      Value<bool> ativo,
      Value<String> senhaResumo,
    });

final class $$PerfisTableReferences
    extends BaseReferences<_$AppDatabase, $PerfisTable, Perfil> {
  $$PerfisTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AcessosTable, List<Acesso>> _acessosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.acessos,
    aliasName: $_aliasNameGenerator(db.perfis.id, db.acessos.perfilId),
  );

  $$AcessosTableProcessedTableManager get acessosRefs {
    final manager = $$AcessosTableTableManager(
      $_db,
      $_db.acessos,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_acessosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RegistrosTable, List<Registro>>
  _registrosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.registros,
    aliasName: $_aliasNameGenerator(db.perfis.id, db.registros.perfilId),
  );

  $$RegistrosTableProcessedTableManager get registrosRefs {
    final manager = $$RegistrosTableTableManager(
      $_db,
      $_db.registros,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_registrosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PerfisTableFilterComposer
    extends Composer<_$AppDatabase, $PerfisTable> {
  $$PerfisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dono => $composableBuilder(
    column: $table.dono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senhaResumo => $composableBuilder(
    column: $table.senhaResumo,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> acessosRefs(
    Expression<bool> Function($$AcessosTableFilterComposer f) f,
  ) {
    final $$AcessosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acessos,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcessosTableFilterComposer(
            $db: $db,
            $table: $db.acessos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> registrosRefs(
    Expression<bool> Function($$RegistrosTableFilterComposer f) f,
  ) {
    final $$RegistrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.registros,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegistrosTableFilterComposer(
            $db: $db,
            $table: $db.registros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfisTableOrderingComposer
    extends Composer<_$AppDatabase, $PerfisTable> {
  $$PerfisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dono => $composableBuilder(
    column: $table.dono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senhaResumo => $composableBuilder(
    column: $table.senhaResumo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerfisTableAnnotationComposer
    extends Composer<_$AppDatabase, $PerfisTable> {
  $$PerfisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get chave =>
      $composableBuilder(column: $table.chave, builder: (column) => column);

  GeneratedColumn<bool> get dono =>
      $composableBuilder(column: $table.dono, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<String> get senhaResumo => $composableBuilder(
    column: $table.senhaResumo,
    builder: (column) => column,
  );

  Expression<T> acessosRefs<T extends Object>(
    Expression<T> Function($$AcessosTableAnnotationComposer a) f,
  ) {
    final $$AcessosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acessos,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcessosTableAnnotationComposer(
            $db: $db,
            $table: $db.acessos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> registrosRefs<T extends Object>(
    Expression<T> Function($$RegistrosTableAnnotationComposer a) f,
  ) {
    final $$RegistrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.registros,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegistrosTableAnnotationComposer(
            $db: $db,
            $table: $db.registros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PerfisTable,
          Perfil,
          $$PerfisTableFilterComposer,
          $$PerfisTableOrderingComposer,
          $$PerfisTableAnnotationComposer,
          $$PerfisTableCreateCompanionBuilder,
          $$PerfisTableUpdateCompanionBuilder,
          (Perfil, $$PerfisTableReferences),
          Perfil,
          PrefetchHooks Function({bool acessosRefs, bool registrosRefs})
        > {
  $$PerfisTableTableManager(_$AppDatabase db, $PerfisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> chave = const Value.absent(),
                Value<bool> dono = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<String> senhaResumo = const Value.absent(),
              }) => PerfisCompanion(
                id: id,
                nome: nome,
                chave: chave,
                dono: dono,
                ativo: ativo,
                senhaResumo: senhaResumo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required String chave,
                Value<bool> dono = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                required String senhaResumo,
              }) => PerfisCompanion.insert(
                id: id,
                nome: nome,
                chave: chave,
                dono: dono,
                ativo: ativo,
                senhaResumo: senhaResumo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PerfisTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({acessosRefs = false, registrosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (acessosRefs) db.acessos,
                    if (registrosRefs) db.registros,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (acessosRefs)
                        await $_getPrefetchedData<Perfil, $PerfisTable, Acesso>(
                          currentTable: table,
                          referencedTable: $$PerfisTableReferences
                              ._acessosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisTableReferences(
                                db,
                                table,
                                p0,
                              ).acessosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (registrosRefs)
                        await $_getPrefetchedData<
                          Perfil,
                          $PerfisTable,
                          Registro
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisTableReferences
                              ._registrosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisTableReferences(
                                db,
                                table,
                                p0,
                              ).registrosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PerfisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PerfisTable,
      Perfil,
      $$PerfisTableFilterComposer,
      $$PerfisTableOrderingComposer,
      $$PerfisTableAnnotationComposer,
      $$PerfisTableCreateCompanionBuilder,
      $$PerfisTableUpdateCompanionBuilder,
      (Perfil, $$PerfisTableReferences),
      Perfil,
      PrefetchHooks Function({bool acessosRefs, bool registrosRefs})
    >;
typedef $$AcessosTableCreateCompanionBuilder =
    AcessosCompanion Function({
      Value<int> perfilId,
      required String bilheteResumo,
      required String aparelho,
      required DateTime desde,
    });
typedef $$AcessosTableUpdateCompanionBuilder =
    AcessosCompanion Function({
      Value<int> perfilId,
      Value<String> bilheteResumo,
      Value<String> aparelho,
      Value<DateTime> desde,
    });

final class $$AcessosTableReferences
    extends BaseReferences<_$AppDatabase, $AcessosTable, Acesso> {
  $$AcessosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PerfisTable _perfilIdTable(_$AppDatabase db) => db.perfis.createAlias(
    $_aliasNameGenerator(db.acessos.perfilId, db.perfis.id),
  );

  $$PerfisTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<int>('perfil_id')!;

    final manager = $$PerfisTableTableManager(
      $_db,
      $_db.perfis,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AcessosTableFilterComposer
    extends Composer<_$AppDatabase, $AcessosTable> {
  $$AcessosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bilheteResumo => $composableBuilder(
    column: $table.bilheteResumo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aparelho => $composableBuilder(
    column: $table.aparelho,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisTableFilterComposer get perfilId {
    final $$PerfisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableFilterComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcessosTableOrderingComposer
    extends Composer<_$AppDatabase, $AcessosTable> {
  $$AcessosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bilheteResumo => $composableBuilder(
    column: $table.bilheteResumo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aparelho => $composableBuilder(
    column: $table.aparelho,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisTableOrderingComposer get perfilId {
    final $$PerfisTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableOrderingComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcessosTableAnnotationComposer
    extends Composer<_$AppDatabase, $AcessosTable> {
  $$AcessosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bilheteResumo => $composableBuilder(
    column: $table.bilheteResumo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aparelho =>
      $composableBuilder(column: $table.aparelho, builder: (column) => column);

  GeneratedColumn<DateTime> get desde =>
      $composableBuilder(column: $table.desde, builder: (column) => column);

  $$PerfisTableAnnotationComposer get perfilId {
    final $$PerfisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableAnnotationComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcessosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AcessosTable,
          Acesso,
          $$AcessosTableFilterComposer,
          $$AcessosTableOrderingComposer,
          $$AcessosTableAnnotationComposer,
          $$AcessosTableCreateCompanionBuilder,
          $$AcessosTableUpdateCompanionBuilder,
          (Acesso, $$AcessosTableReferences),
          Acesso,
          PrefetchHooks Function({bool perfilId})
        > {
  $$AcessosTableTableManager(_$AppDatabase db, $AcessosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AcessosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AcessosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AcessosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> perfilId = const Value.absent(),
                Value<String> bilheteResumo = const Value.absent(),
                Value<String> aparelho = const Value.absent(),
                Value<DateTime> desde = const Value.absent(),
              }) => AcessosCompanion(
                perfilId: perfilId,
                bilheteResumo: bilheteResumo,
                aparelho: aparelho,
                desde: desde,
              ),
          createCompanionCallback:
              ({
                Value<int> perfilId = const Value.absent(),
                required String bilheteResumo,
                required String aparelho,
                required DateTime desde,
              }) => AcessosCompanion.insert(
                perfilId: perfilId,
                bilheteResumo: bilheteResumo,
                aparelho: aparelho,
                desde: desde,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AcessosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.perfilId,
                                referencedTable: $$AcessosTableReferences
                                    ._perfilIdTable(db),
                                referencedColumn: $$AcessosTableReferences
                                    ._perfilIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AcessosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AcessosTable,
      Acesso,
      $$AcessosTableFilterComposer,
      $$AcessosTableOrderingComposer,
      $$AcessosTableAnnotationComposer,
      $$AcessosTableCreateCompanionBuilder,
      $$AcessosTableUpdateCompanionBuilder,
      (Acesso, $$AcessosTableReferences),
      Acesso,
      PrefetchHooks Function({bool perfilId})
    >;
typedef $$RegistrosTableCreateCompanionBuilder =
    RegistrosCompanion Function({
      Value<int> id,
      Value<int?> ordemId,
      required int perfilId,
      required String acao,
      Value<bool> soDono,
      required DateTime quando,
    });
typedef $$RegistrosTableUpdateCompanionBuilder =
    RegistrosCompanion Function({
      Value<int> id,
      Value<int?> ordemId,
      Value<int> perfilId,
      Value<String> acao,
      Value<bool> soDono,
      Value<DateTime> quando,
    });

final class $$RegistrosTableReferences
    extends BaseReferences<_$AppDatabase, $RegistrosTable, Registro> {
  $$RegistrosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PerfisTable _perfilIdTable(_$AppDatabase db) => db.perfis.createAlias(
    $_aliasNameGenerator(db.registros.perfilId, db.perfis.id),
  );

  $$PerfisTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<int>('perfil_id')!;

    final manager = $$PerfisTableTableManager(
      $_db,
      $_db.perfis,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RegistrosTableFilterComposer
    extends Composer<_$AppDatabase, $RegistrosTable> {
  $$RegistrosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordemId => $composableBuilder(
    column: $table.ordemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acao => $composableBuilder(
    column: $table.acao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soDono => $composableBuilder(
    column: $table.soDono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get quando => $composableBuilder(
    column: $table.quando,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisTableFilterComposer get perfilId {
    final $$PerfisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableFilterComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosTableOrderingComposer
    extends Composer<_$AppDatabase, $RegistrosTable> {
  $$RegistrosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordemId => $composableBuilder(
    column: $table.ordemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acao => $composableBuilder(
    column: $table.acao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soDono => $composableBuilder(
    column: $table.soDono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get quando => $composableBuilder(
    column: $table.quando,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisTableOrderingComposer get perfilId {
    final $$PerfisTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableOrderingComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosTableAnnotationComposer
    extends Composer<_$AppDatabase, $RegistrosTable> {
  $$RegistrosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ordemId =>
      $composableBuilder(column: $table.ordemId, builder: (column) => column);

  GeneratedColumn<String> get acao =>
      $composableBuilder(column: $table.acao, builder: (column) => column);

  GeneratedColumn<bool> get soDono =>
      $composableBuilder(column: $table.soDono, builder: (column) => column);

  GeneratedColumn<DateTime> get quando =>
      $composableBuilder(column: $table.quando, builder: (column) => column);

  $$PerfisTableAnnotationComposer get perfilId {
    final $$PerfisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableAnnotationComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RegistrosTable,
          Registro,
          $$RegistrosTableFilterComposer,
          $$RegistrosTableOrderingComposer,
          $$RegistrosTableAnnotationComposer,
          $$RegistrosTableCreateCompanionBuilder,
          $$RegistrosTableUpdateCompanionBuilder,
          (Registro, $$RegistrosTableReferences),
          Registro,
          PrefetchHooks Function({bool perfilId})
        > {
  $$RegistrosTableTableManager(_$AppDatabase db, $RegistrosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> ordemId = const Value.absent(),
                Value<int> perfilId = const Value.absent(),
                Value<String> acao = const Value.absent(),
                Value<bool> soDono = const Value.absent(),
                Value<DateTime> quando = const Value.absent(),
              }) => RegistrosCompanion(
                id: id,
                ordemId: ordemId,
                perfilId: perfilId,
                acao: acao,
                soDono: soDono,
                quando: quando,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> ordemId = const Value.absent(),
                required int perfilId,
                required String acao,
                Value<bool> soDono = const Value.absent(),
                required DateTime quando,
              }) => RegistrosCompanion.insert(
                id: id,
                ordemId: ordemId,
                perfilId: perfilId,
                acao: acao,
                soDono: soDono,
                quando: quando,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RegistrosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.perfilId,
                                referencedTable: $$RegistrosTableReferences
                                    ._perfilIdTable(db),
                                referencedColumn: $$RegistrosTableReferences
                                    ._perfilIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RegistrosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RegistrosTable,
      Registro,
      $$RegistrosTableFilterComposer,
      $$RegistrosTableOrderingComposer,
      $$RegistrosTableAnnotationComposer,
      $$RegistrosTableCreateCompanionBuilder,
      $$RegistrosTableUpdateCompanionBuilder,
      (Registro, $$RegistrosTableReferences),
      Registro,
      PrefetchHooks Function({bool perfilId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$AparelhosTableTableManager get aparelhos =>
      $$AparelhosTableTableManager(_db, _db.aparelhos);
  $$OrdensServicoTableTableManager get ordensServico =>
      $$OrdensServicoTableTableManager(_db, _db.ordensServico);
  $$AprovacoesTableTableManager get aprovacoes =>
      $$AprovacoesTableTableManager(_db, _db.aprovacoes);
  $$PagamentosTableTableManager get pagamentos =>
      $$PagamentosTableTableManager(_db, _db.pagamentos);
  $$PerfisTableTableManager get perfis =>
      $$PerfisTableTableManager(_db, _db.perfis);
  $$AcessosTableTableManager get acessos =>
      $$AcessosTableTableManager(_db, _db.acessos);
  $$RegistrosTableTableManager get registros =>
      $$RegistrosTableTableManager(_db, _db.registros);
}

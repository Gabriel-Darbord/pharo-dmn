"
I write expressions of FEEL at random.

	(FEELExpressionMaker seed: 7) next	""'if false then 0.5 else count([3, 1])'""

I fill forms. A form is a text for a value of some type, with holes for other values: {number} is any expression that gives a number. {name} is a new name for a variable, and from {let number} on, the holes that ask for a number may use this name. {item number} does the same for the name item in a filter. Now and then I put a value of a wrong type into a hole, because the standard tells what happens then.

I remember the expressions that stand inside of others, when they use no variable from outside: two engines that differ about an expression often differ already about one of its parts.

Instance Variables
	random: a Random. The same seed gives the same expressions
	names: associations from the variables in reach to their types
	used: the associations of names that the current expression uses
	depth: how many forms may still stand inside of each other
	forms: a Dictionary from types to their forms
	inner: the expressions remembered since the last one started
	parts: a Dictionary from each expression that uses no variable from outside to the ones inside of it
"
Class {
	#name : 'FEELExpressionMaker',
	#superclass : 'Object',
	#instVars : [
		'random',
		'names',
		'depth',
		'forms',
		'parts',
		'inner',
		'used'
	],
	#category : 'DMN-Tests-Judge',
	#package : 'DMN-Tests',
	#tag : 'Judge'
}

{ #category : 'instance creation' }
FEELExpressionMaker class >> seed: anInteger [

	^ self new
		  setRandom: (Random seed: anInteger);
		  yourself
]

{ #category : 'forms' }
FEELExpressionMaker >> booleanForms [

	^ {
		  #( 'true' 'false' ).
		  #( '<number> <less> <number>' '<number> <more>= <number>' '<number> = <number>' '<number> != <number>' '<string> = <string>'
		     '<string> <less> <string>' '<date> <less>= <date>' '<moment> <more> <moment>' '<time> <less> <time>' '<duration> <less> <duration>'
		     '<duration> = <duration>' '<duration> in (<more>= <duration>)' '<months> <more>= <months>' '<numbers> = <numbers>'
		     '<context> = <context>' '<boolean> = <boolean>' '(<boolean> and <boolean>)' '(<boolean> or <boolean>)'
		     'not(<boolean>)' '<number> between <number> and <number>' '<number> in <range>' '<number> in (<less> <number>, <more> <number>)'
		     '<number> in <numbers>' '<number> in (<number>, <range>)' '<date> in [<date>..<date>]' '(some <name> in <numbers> satisfies <let number><boolean>)'
		     '(every <name> in <numbers> satisfies <let number><boolean>)' '(every <name> in <strings> satisfies <let string><boolean>)'
		     'contains(<string>, <string>)' 'starts with(<string>, <string>)' 'ends with(<string>, <string>)'
		     'matches(<string>, "[a-c]+")' 'matches(<string>, "^A.*$", "i")' 'list contains(<numbers>, <number>)'
		     'list contains(<strings>, <string>)' 'even(<number>)' 'odd(<number>)' 'all([<boolean>, <boolean>])'
		     'any([<boolean>, <boolean>])' 'any([])' 'all(<boolean>, <boolean>)' '<number> instance of number'
		     '<string> instance of string' '<date> instance of date' '<numbers> instance of list<less>number<more>'
		     '<context> instance of context<less>a: number<more>' '<duration> instance of days and time duration'
		     '<number> = null' '<string> != null' 'null = null' 'before(<number>, <number>)' 'before(<range>, <number>)'
		     'after(<range>, <range>)' 'meets(<range>, <range>)' 'met by(<range>, <range>)' 'overlaps(<range>, <range>)'
		     'overlaps before(<range>, <range>)' 'overlaps after(<range>, <range>)' 'finishes(<number>, <range>)'
		     'finishes(<range>, <range>)' 'finished by(<range>, <range>)' 'includes(<range>, <number>)' 'includes(<range>, <range>)'
		     'during(<number>, <range>)' 'during(<range>, <range>)' 'starts(<range>, <range>)' 'started by(<range>, <number>)'
		     'coincides(<range>, <range>)' 'coincides(<number>, <number>)' 'is(<number>, <number>)' 'is(<date>, <date>)'
		     '(if <boolean> then <boolean> else <boolean>)' ) }
]

{ #category : 'forms' }
FEELExpressionMaker >> contextForms [

	^ {
		  #( '{}' '{a: 1, b: "x"}' '{a: null}' '{"a": 2, b: "y", total cost: 3}' ).
		  #( '{a: <number>, b: <string>}' '{a: <number>, b: string(a)}' '{<name>: <number><let number>, a: <number>}'
		     'context put(<context>, "a", <number>)' 'context merge([<context>, <context>])' 'context([{key: "a", value: <number>}, {key: "b", value: <string>}])'
		     '[<context>, <context>][1]' '[<context>, <context>][a = <number>][1]' '(if <boolean> then <context> else <context>)'
		     '{a: {b: <number>}}.a' 'get entries(<context>)[1]' ) }
]

{ #category : 'forms' }
FEELExpressionMaker >> dateForms [

	^ {
		  #( 'date("2024-02-29")' 'date("2023-12-31")' 'date(2025, 1, 1)' '@"2024-01-31"' 'date("1999-01-01")' ).
		  #( '(<date> + <months>)' '(<date> - <months>)' '(<date> + duration("P3D"))' 'date(<moment>)' '(if <boolean> then <date> else <date>)'
		     'date(2024, <number>, 10)' 'min(<date>, <date>)' '[<date>, <date>][1]' 'date(string(<date>))' ) }
]

{ #category : 'forms' }
FEELExpressionMaker >> durationForms [

	^ {
		  #( 'duration("P1D")' 'duration("PT2H30M")' '@"-PT36H"' 'duration("P1DT12H30M15S")' 'duration("PT0S")' 'duration("PT0.9S")'
		     '@"-PT0.5S"' ).
		  #( '(<duration> + <duration>)' '(<duration> - <duration>)' '(<duration> * <number>)' '(<number> * <duration>)'
		     '(<duration> / 2)' '(<moment> - <moment>)' '(<date> - <date>)' '(<time> - <time>)' 'abs(<duration>)' '-(<duration>)'
		     'sum(<duration>, <duration>)' '(if <boolean> then <duration> else <duration>)'
		     'duration(string(<duration>))' 'max(<duration>, <duration>)' 'min([<duration>, <duration>])' ) }
]

{ #category : 'private' }
FEELExpressionMaker >> fill: aString [
	"Write the form with its holes filled."

	| name input |
	input := aString readStream.
	^ String streamContents: [ :stream |
			  [
				  stream << (input upTo: $<).
				  input atEnd ] whileFalse: [
					  | hole |
					  hole := input upTo: $>.
					  hole = 'name'
						  ifTrue: [
								  name := self newName.
								  stream << name ]
						  ifFalse: [ stream << (self fillHole: hole name: name) ] ] ]
]

{ #category : 'private' }
FEELExpressionMaker >> fillHole: aString name: aName [

	(aString beginsWith: 'let ') ifTrue: [
			names add: aName -> (aString allButFirst: 4).
			^ '' ].
	(aString beginsWith: 'item ') ifTrue: [
			names add: 'item' -> (aString allButFirst: 5).
			^ '' ].
	aString = 'less' ifTrue: [ ^ '<' ].
	aString = 'more' ifTrue: [ ^ '>' ].
	aString = 'end' ifTrue: [
			names removeLast.
			^ '' ].
	^ self valueOf: aString
]

{ #category : 'forms' }
FEELExpressionMaker >> momentForms [

	^ {
		  #( 'date and time("2024-02-29T10:00:00")' '@"2024-03-31T01:30:00"' 'date and time("2024-01-01T00:00:00Z")'
		     'date and time("2023-10-29T02:30:00+01:00")' 'date and time("2024-06-15T12:00:00@Europe/Paris")' ).
		  #( '(<moment> + <duration>)' '(<moment> - <duration>)' '(<moment> + <months>)' 'date and time(<date>, <time>)'
		     '(if <boolean> then <moment> else <moment>)' 'max(<moment>, <moment>)' ) }
]

{ #category : 'forms' }
FEELExpressionMaker >> monthsForms [

	^ {
		  #( 'duration("P1Y")' 'duration("P2M")' '@"P1Y6M"' 'duration("-P13M")' ).
		  #( '(<months> + <months>)' '(<months> - <months>)' '(<months> * 2)' '(<months> / 2)' '(<months> * <number>)'
		     'years and months duration(<date>, <date>)' 'abs(<months>)' '-(<months>)' '(if <boolean> then <months> else <months>)' ) }
]

{ #category : 'private' }
FEELExpressionMaker >> newName [

	^ self oneOf: #( 'x' 'y' 'total cost' 'n 1' 'my_name' 'Order' 'price of one' )
]

{ #category : 'private' }
FEELExpressionMaker >> newValueOf: aString [

	| known text start outer |
	depth := depth - 1.
	known := names copy.
	outer := used.
	used := IdentitySet new.
	start := inner size + 1.
	text := self fill: (self oneOf: ((forms at: aString) at: (depth >= 0
					           ifTrue: [ 2 ]
					           ifFalse: [ 1 ]))).
	names := known.
	depth := depth + 1.
	used := used select: [ :each | known identityIncludes: each ].
	used ifEmpty: [ self remember: text partsFrom: start ].
	used addAll: outer.
	^ text
]

{ #category : 'accessing' }
FEELExpressionMaker >> next [
	"Answer a new expression."

	depth := random nextInteger: 4.
	names removeAll.
	used := IdentitySet new.
	inner := OrderedCollection new.
	^ self newValueOf: (self oneOf: forms keys sorted)
]

{ #category : 'forms' }
FEELExpressionMaker >> numberForms [

	^ {
		  #( '0' '1' '2' '3' '7' '10' '0.5' '-1' '-2.5' '100' '.25' '1.10' '12345678901234567890' '0.000001' ).
		  #( '<number> + <number>' '(<number> - <number>)' '<number> * <number>' '(<number>) / (<number>)' '-(<number>)' '(<number>) ** 2'
		     'abs(<number>)' 'floor(<number>)' 'ceiling(<number>)' 'floor(<number>, 1)' 'decimal(<number>, 2)' 'round up(<number>, 1)'
		     'round down(<number>, 1)' 'round half up(<number>, 1)' 'round half down(<number>, 1)' 'modulo(<number>, <number>)'
		     'modulo(<number>, 4)' 'sqrt(abs(<number>))' 'count(<numbers>)' 'sum(<numbers>)' 'min(<numbers>)' 'max(<numbers>)'
		     'mean(<numbers>)' 'median(<numbers>)' 'product(<numbers>)' 'min(<number>, <number>)' 'sum(<number>, <number>, 1)'
		     'string length(<string>)' '(if <boolean> then <number> else <number>)' '<numbers>[1]' '<numbers>[-1]' '<numbers>[<number>]'
		     '<date>.year' '(<date>).month' '(<date>).weekday' '(<moment>).hour' '(<moment>).second' '(<duration>).days'
		     '(<duration>).hours' '(<months>).years' '(<months>).months' '(<duration>) / (<duration>)' '(<months>) / (<months>)'
		     '(<context>).a' '{<name>: <number><let number>, result: <number>}.result'
		     '(function(<name>) <let number><number><end>)(<number>)' 'number("1,234.50", ",", ".")' 'number(string(<number>))'
		     'day of year(<date>)' 'week of year(<date>)' 'get value({a: <number>}, "a")' 'min([<number>, <number>])'
		     'count(<strings>)' '(<range>).start' '(<range>).end' '(for <name> in <numbers> return <let number><number>)' ) }
]

{ #category : 'forms' }
FEELExpressionMaker >> numbersForms [

	^ {
		  #( '[]' '[1]' '[1, 2, 3]' '[3, 1, 2, 3]' '[0.5, -1]' '[1, null, 2]' ).
		  #( '[<number>, <number>]' '[<number>, <number>, <number>]' '<numbers>[<item number><boolean>]'
		     '<numbers>[item <item number><more> <number>]' '(for <name> in <numbers> return <let number><number>)'
		     '(for <name> in 1..3 return <let number><number>)' '(for <name> in 3..1 return <let number><number>)'
		     '(for i in <numbers>, j in [1, 2] return i * j)' '(for i in 0..4 return if i = 0 then 1 else i * partial[-1])'
		     'append(<numbers>, <number>)' 'concatenate(<numbers>, <numbers>)' 'union(<numbers>, <numbers>)'
		     'distinct values(<numbers>)' 'reverse(<numbers>)' 'flatten([<numbers>, [<number>]])' 'sublist(<numbers>, 1, 2)'
		     'sublist(<numbers>, <number>)' 'sublist(<numbers>, -1)' 'insert before(<numbers>, 1, <number>)'
		     'insert before(<numbers>, <number>, <number>)' 'remove(<numbers>, 1)' 'remove(<numbers>, <number>)'
		     'index of(<numbers>, <number>)' 'sort(<numbers>, function(x, y) x <less> y)' 'sort(<numbers>, function(x, y) x <more> y)'
		     'mode(<numbers>)' 'list replace(<numbers>, 1, <number>)' 'list replace(<numbers>, function(item, newItem) item <more> newItem, <number>)'
		     '(if <boolean> then <numbers> else <numbers>)' '[<context>, {a: <number>}].a' '[<context>, {a: <number>}][a <more> <number>].a' ) }
]

{ #category : 'private' }
FEELExpressionMaker >> oneOf: aCollection [

	^ aCollection at: (random nextInteger: aCollection size)
]

{ #category : 'accessing' }
FEELExpressionMaker >> parts [
	"Answer a Dictionary from each expression that uses no variable from outside to the ones inside of it."

	^ parts
]

{ #category : 'forms' }
FEELExpressionMaker >> rangeForms [

	^ {
		  #( '[1..3]' '(1..3)' '[2..5)' ']0..2]' '[3..7]' ).
		  #( '[1..<number>]' '(<number>..10]' '[<number>..<number>]' '(<less> <number>)' '(<more>= <number>)' 'range("[1..3]")' ) }
]

{ #category : 'private' }
FEELExpressionMaker >> remember: aString partsFrom: anInteger [

	parts at: aString ifAbsentPut: [ (inner copyFrom: anInteger to: inner size) asSet copyWithout: aString ].
	inner add: aString
]

{ #category : 'initialization' }
FEELExpressionMaker >> setRandom: aRandom [

	random := aRandom.
	names := OrderedCollection new.
	parts := OrderedDictionary new.
	forms := Dictionary new.
	(self class methods select: [ :each | each protocolName = 'forms' ]) do: [ :each |
		forms at: (each selector allButLast: 'Forms' size) put: (each valueWithReceiver: self arguments: #(  )) ]
]

{ #category : 'forms' }
FEELExpressionMaker >> stringForms [

	^ {
		  #( '""' '"a"' '"abc"' '"Ab c"' '"b"' '"foobar"' '"a\"b"' '"\u00e9t\u00e9"' '"\U01F40Eab"' '"1.5"' '"x,y,,z"' ).
		  #( '<string> + <string>' 'upper case(<string>)' 'lower case(<string>)' 'substring(<string>, <number>)'
		     'substring(<string>, 2)' 'substring(<string>, -2, 1)' 'substring(<string>, 1, 2)' 'substring before(<string>, <string>)'
		     'substring after(<string>, <string>)' 'replace(<string>, "[ab]", "-")' 'replace(<string>, "(a)(b)", "$2$1")'
		     'string(<number>)' 'string(<boolean>)' 'string(<date>)' 'string(<numbers>)' 'string(<duration>)' 'string(<string>)'
		     'string join(<strings>)' 'string join(<strings>, "-")' '(if <boolean> then <string> else <string>)'
		     '<strings>[1]' '<strings>[<number>]' 'day of week(<date>)' 'month of year(<date>)' '(<context>).b' 'min(<strings>)'
		     'max(<strings>)' '{b: <string>}.b' '(function(<name>) <let string><string><end>)(<string>)' ) }
]

{ #category : 'forms' }
FEELExpressionMaker >> stringsForms [

	^ {
		  #( '["a"]' '["b", "a", "b"]' '[]' '["x", null]' ).
		  #( '[<string>, <string>]' 'split(<string>, ",")' 'split(<string>, "a")' '<strings>[<item string><boolean>]'
		     '(for <name> in <strings> return <let string><string>)' 'append(<strings>, <string>)' 'distinct values(<strings>)'
		     'sort(<strings>, function(x, y) x <less> y)' 'reverse(<strings>)' 'get entries(<context>).key' ) }
]

{ #category : 'forms' }
FEELExpressionMaker >> timeForms [

	^ {
		  #( 'time("10:30:00")' '@"23:59:59"' 'time("00:00:00Z")' 'time("12:00:00+02:00")' 'time(8, 15, 0)' 'time(8, 15, 30, duration("PT1H"))' ).
		  #( '(<time> + <duration>)' '(<time> - <duration>)' 'time(<moment>)' '(if <boolean> then <time> else <time>)' ) }
]

{ #category : 'private' }
FEELExpressionMaker >> valueOf: aString [
	"One value of forty has any type, to see that both engines take errors in the same way."

	(random nextInteger: 40) = 1 ifTrue: [ ^ '({1})' format: { (self valueOfType: (self oneOf: forms keys sorted)) } ].
	^ self valueOfType: aString
]

{ #category : 'private' }
FEELExpressionMaker >> valueOfType: aString [

	| known variable |
	known := names select: [ :each | each value = aString ].
	(known isEmpty or: [ (random nextInteger: 3) = 1 ]) ifTrue: [ ^ self newValueOf: aString ].
	variable := self oneOf: known.
	used add: variable.
	^ variable key
]

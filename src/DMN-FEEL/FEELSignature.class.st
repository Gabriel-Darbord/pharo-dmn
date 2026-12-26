"
I am one list of parameters of a FEELBuiltin. The pragma of a method of FEELLibrary writes me:

	<feel: 'substring' with: 'string: string, start position: number, length: number?' answers: 'string'>

The sign ? after a type means that the argument can be left out. The sign ! means that it can be null. Three points after the name of a list mean that its elements can be given one by one.

Instance Variables
	selector: the method of FEELLibrary
	parameters, types: the names and the types, in the order of the call
	resultType: a FEELType
	required: how many arguments cannot be left out
	isVariadic: whether the last parameter takes all the other arguments
	nullables: for each parameter, whether it can be null
"
Class {
	#name : 'FEELSignature',
	#superclass : 'Object',
	#instVars : [
		'selector',
		'parameters',
		'types',
		'resultType',
		'required',
		'isVariadic',
		'nullables'
	],
	#category : 'DMN-FEEL-Functions',
	#package : 'DMN-FEEL',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
FEELSignature class >> pragma: aPragma [

	^ self new
		  setSelector: aPragma methodSelector
		  parameters: (aPragma argumentAt: 2)
		  resultType: (self typeNamed: (aPragma argumentAt: 3))
]

{ #category : 'instance creation' }
FEELSignature class >> typeNamed: aName [
	"Some names stand for a list, to keep the pragmas short."

	aName = 'numbers' ifTrue: [ ^ FEELType listOf: FEELType number ].
	aName = 'strings' ifTrue: [ ^ FEELType listOf: FEELType string ].
	aName = 'booleans' ifTrue: [ ^ FEELType listOf: FEELType boolean ].
	aName = 'contexts' ifTrue: [ ^ FEELType listOf: FEELType context ].
	aName = 'lists' ifTrue: [ ^ FEELType listOf: FEELType list ].
	aName = 'any' ifTrue: [ ^ FEELType any ].
	aName = 'range' ifTrue: [ ^ FEELType range ].
	aName = 'function' ifTrue: [ ^ FEELType function ].
	aName = 'duration' ifTrue: [ ^ FEELType daysDuration ].
	^ FEELType named: aName
]

{ #category : 'testing' }
FEELSignature >> acceptsCount: anInteger [

	^ anInteger >= required and: [ isVariadic or: [ anInteger <= parameters size ] ]
]

{ #category : 'testing' }
FEELSignature >> acceptsNames: someNames [

	^ (parameters includesAll: someNames) and: [
		  (1 to: required) allSatisfy: [ :index | someNames includes: (parameters at: index) ] ]
]

{ #category : 'evaluating' }
FEELSignature >> argumentsFor: someValues [
	"Answer one value of the right type for each parameter. An argument that is left out is null."

	| values |
	values := isVariadic
		          ifTrue: [ self gather: someValues ]
		          ifFalse: [ someValues ].
	^ (1 to: parameters size) collect: [ :index | index > values size ifFalse: [ self convert: (values at: index) at: index ] ]
]

{ #category : 'private' }
FEELSignature >> convert: aValue at: index [
	"A list with one null is a null too, for a parameter that takes no list."

	| value |
	value := (types at: index) coerce: aValue.
	(value isNil and: [ (nullables at: index) not ]) ifTrue: [
		FEELFailure signal: ('The argument {1} is null' format: { (parameters at: index) }) ].
	^ value
]

{ #category : 'private' }
FEELSignature >> convertNamed: someValues names: someNames [
	"An argument that is left out is null, and this is no error."

	^ parameters collectWithIndex: [ :each :index |
			  | position |
			  position := someNames indexOf: each.
			  position = 0 ifFalse: [ self convert: (someValues at: position) at: index ] ]
]

{ #category : 'private' }
FEELSignature >> gather: someValues [
	"Put the last arguments into one list. A function that takes nothing else can get this list itself, as in min([1, 2])."

	| count type |
	count := parameters size - 1.
	type := types last elementType.
	(someValues size = 1 and: [ count = 0 and: [ type isList not ] ]) ifTrue: [
		(someValues first isNil or: [ someValues first feelType isList ]) ifTrue: [ ^ someValues ] ].
	^ (someValues first: count) copyWith: ((someValues allButFirst: count) collect: [ :each | type coerce: each ])
]

{ #category : 'accessing' }
FEELSignature >> parameters [

	^ parameters
]

{ #category : 'initialization' }
FEELSignature >> readParameter: aString at: index [

	| parts name typeName |
	parts := aString splitOn: ': '.
	name := parts first.
	typeName := parts second copyWithoutAll: '?!'.
	(name endsWith: '...') ifTrue: [
			isVariadic := true.
			name := name allButLast: 3 ].
	(parts second includes: $?) ifFalse: [ required := index ].
	nullables at: index put: ((parts second includes: $!) or: [ typeName = 'any' ]).
	parameters at: index put: name.
	types at: index put: (self class typeNamed: typeName)
]

{ #category : 'accessing' }
FEELSignature >> resultType [

	^ resultType
]

{ #category : 'accessing' }
FEELSignature >> selector [

	^ selector
]

{ #category : 'initialization' }
FEELSignature >> setSelector: aSymbol parameters: aString resultType: aType [

	| parts |
	selector := aSymbol.
	resultType := aType.
	parts := (aString splitOn: ', ') reject: [ :each | each isEmpty ].
	parameters := Array new: parts size.
	types := Array new: parts size.
	nullables := Array new: parts size.
	required := 0.
	isVariadic := false.
	parts doWithIndex: [ :part :index | self readParameter: part at: index ]
]

{ #category : 'accessing' }
FEELSignature >> types [

	^ types
]

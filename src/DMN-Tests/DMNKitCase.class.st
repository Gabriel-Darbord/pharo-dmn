"
I am one case of the official kit. I run a model with the values of the case, and I say what differs from the result that the case wants.

	(DMNKit new caseNamed: '0001-input-data-string-test-01/001') problem. ""nil""

Instance Variables
	file: the DMNKitFile that holds me
	xml: my element in the file
"
Class {
	#name : 'DMNKitCase',
	#superclass : 'Object',
	#instVars : [
		'file',
		'xml'
	],
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'private' }
DMNKitCase >> argumentNameOf: anInputNode [
	"The namespace says that the input belongs to an imported model."

	| name |
	name := anInputNode attributeAt: 'name'.
	(anInputNode includesAttribute: 'namespace') ifFalse: [ ^ name ].
	^ (self model nodeNamed: (xml attributeAt: 'invocableName')) qualifiedNameOf: ((self modelOf: anInputNode) nodeNamed: name)
]

{ #category : 'private' }
DMNKitCase >> compare: aValue with: aResultNode type: aFEELType [

	| expected |
	expected := aResultNode elements
		            detect: [ :each | each localName = 'expected' ]
		            ifFound: [ :each | self valueIn: each type: aFEELType ]
		            ifNone: [ nil ].
	^ (self is: aValue sameAs: expected) ifFalse: [
			  '{1} gives {2} instead of {3}' format: {
					  (aResultNode attributeAt: 'name').
					  (FEELType shortTextOf: aValue).
					  (FEELType shortTextOf: expected) } ]
]

{ #category : 'private' }
DMNKitCase >> contextIn: someElements type: aFEELType [

	| context |
	context := OrderedDictionary new.
	someElements do: [ :each |
			| name |
			name := each attributeAt: 'name'.
			context at: name put: ((self isNil: each) ifFalse: [ self valueIn: each type: (aFEELType memberTypeAt: name) ]) ].
	^ context
]

{ #category : 'private' }
DMNKitCase >> elementsNamed: aName [

	^ xml elements select: [ :each | each localName = aName ]
]

{ #category : 'accessing' }
DMNKitCase >> exception [
	"Answer the reason why I do not pass, or nil when I must pass."

	^ file kit exceptions at: self path ifAbsent: [ nil ]
]

{ #category : 'accessing' }
DMNKitCase >> file [

	^ file
]

{ #category : 'accessing' }
DMNKitCase >> id [

	^ xml attributeAt: 'id' ifAbsent: [ '' ]
]

{ #category : 'values' }
DMNKitCase >> is: aValue sameAs: anExpectedValue [
	"The runners of the kit accept a small difference between two numbers, and so do I."

	aValue ifNil: [ ^ anExpectedValue isNil ].
	anExpectedValue ifNil: [ ^ false ].
	(aValue isNumber and: [ anExpectedValue isNumber ]) ifTrue: [ ^ (aValue - anExpectedValue) abs < (Decimal fromString: '1E-8') ].
	(aValue isArray and: [ anExpectedValue isArray ]) ifTrue: [
			^ aValue size = anExpectedValue size and: [
				  (1 to: aValue size) allSatisfy: [ :index | self is: (aValue at: index) sameAs: (anExpectedValue at: index) ] ] ].
	(aValue isDictionary and: [ anExpectedValue isDictionary ]) ifTrue: [
			^ aValue size = anExpectedValue size and: [
					  aValue associations allSatisfy: [ :each |
						  (anExpectedValue includesKey: each key) and: [ self is: each value sameAs: (anExpectedValue at: each key) ] ] ] ].
	^ aValue = anExpectedValue
]

{ #category : 'testing' }
DMNKitCase >> isCall [
	"Say whether I call a function of the model and not a decision."

	^ #( 'bkm' 'decisionService' ) includes: (xml attributeAt: 'type' ifAbsent: [ 'decision' ])
]

{ #category : 'values' }
DMNKitCase >> isNil: anXMLElement [

	^ (anXMLElement attributeAt: 'xsi:nil' ifAbsent: [ 'false' ]) = 'true'
]

{ #category : 'accessing' }
DMNKitCase >> model [

	^ file model
]

{ #category : 'private' }
DMNKitCase >> modelOf: anXMLElement [
	"An input or a result may belong to an imported model."

	| namespace |
	namespace := anXMLElement attributeAt: 'namespace' ifAbsent: [ ^ self model ].
	^ self model allModels detect: [ :each | each namespace = namespace ]
]

{ #category : 'accessing' }
DMNKitCase >> path [

	^ '/' join: {
			  file name.
			  self id }
]

{ #category : 'printing' }
DMNKitCase >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self path << ')'
]

{ #category : 'running' }
DMNKitCase >> problem [
	"Answer nil if I pass, or a text."

	| run |
	run := self model newRun.
	^ self isCall
		  ifTrue: [ self problemOfCallIn: run ]
		  ifFalse: [ self problemOfDecisionsIn: run ]
]

{ #category : 'private' }
DMNKitCase >> problemOfCallIn: aRun [
	"A service with several results answers a context."

	| arguments value results |
	arguments := OrderedDictionary new.
	(self elementsNamed: 'inputNode') do: [ :each |
		arguments at: (self argumentNameOf: each) put: (self valueIn: each type: FEELType any) ].
	value := aRun call: (xml attributeAt: 'invocableName') with: arguments.
	results := self elementsNamed: 'resultNode'.
	results size = 1 ifTrue: [ ^ self compare: value with: results first type: FEELType any ].
	results do: [ :each |
			(self compare: (self resultNamed: (each attributeAt: 'name') of: value) with: each type: FEELType any) ifNotNil: [ :problem |
				^ problem ] ].
	^ nil
]

{ #category : 'private' }
DMNKitCase >> problemOfDecisionsIn: aRun [

	(self elementsNamed: 'inputNode') do: [ :each |
			| node |
			node := (self modelOf: each) informationNamed: (each attributeAt: 'name').
			aRun atNode: node put: (self valueIn: each type: node type) ].
	(self elementsNamed: 'resultNode') do: [ :each |
			| node |
			node := (self modelOf: each) nodeNamed: (each attributeAt: 'name').
			(self compare: (aRun valueOfNode: node) with: each type: node type) ifNotNil: [ :problem | ^ problem ] ].
	^ nil
]

{ #category : 'private' }
DMNKitCase >> resultNamed: aName of: aContext [
	"The result of an imported decision stands behind the name of the import."

	^ (aName splitOn: $.) inject: aContext into: [ :context :name | context at: name ]
]

{ #category : 'initialization' }
DMNKitCase >> setFile: aDMNKitFile xml: anXMLElement [

	file := aDMNKitFile.
	xml := anXMLElement
]

{ #category : 'private' }
DMNKitCase >> simpleValueIn: anXMLElement type: aFEELType [
	"Without a type, an empty text stands for null."

	| text |
	text := anXMLElement contentString.
	(anXMLElement attributeAt: 'xsi:type' ifAbsent: [ nil ]) ifNotNil: [ :type |
		^ self valueOf: text typeNamed: (type copyAfter: $:) ].
	text ifEmpty: [ ^ nil ].
	aFEELType structure = FEELType number ifTrue: [ ^ self valueOf: text typeNamed: 'decimal' ].
	aFEELType structure = FEELType boolean ifTrue: [ ^ self valueOf: text typeNamed: 'boolean' ].
	^ self valueOf: text typeNamed: (aFEELType isTemporal
			   ifTrue: [ 'dateTime' ]
			   ifFalse: [ 'string' ])
]

{ #category : 'private' }
DMNKitCase >> valueIn: anXMLElement type: aFEELType [
	"The element holds a value, a list, or the entries of a context. The type is the one that the model gives: some texts of the kit have no type of their own."

	| parts |
	parts := anXMLElement elements reject: [ :each | each localName = 'extensionElements' ].
	parts isEmpty ifTrue: [ ^ nil ].
	parts first localName = 'component' ifTrue: [ ^ self contextIn: parts type: aFEELType ].
	^ (self isNil: parts first) ifFalse: [
			  parts first localName = 'list'
				  ifTrue: [ parts first elements collect: [ :each | self valueIn: each type: aFEELType elementType ] as: Array ]
				  ifFalse: [ self simpleValueIn: parts first type: aFEELType ] ]
]

{ #category : 'values' }
DMNKitCase >> valueOf: aString typeNamed: aName [
	"The type is one of XML Schema."

	aName = 'string' ifTrue: [ ^ aString ].
	aName = 'boolean' ifTrue: [ ^ aString trimBoth = 'true' ].
	^ (#( 'decimal' 'double' ) includes: aName)
		  ifTrue: [ Decimal fromString: aString trimBoth ]
		  ifFalse: [ (FEELTemporalReader on: aString trimBoth) any ]
]

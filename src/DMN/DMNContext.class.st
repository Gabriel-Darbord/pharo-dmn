"
I am a box with entries. Each entry sees the entries before it. When the last entry has no name, its value is my value; otherwise my value is a context.

Instance Variables
	entries: an Array of DMNContextEntry
"
Class {
	#name : 'DMNContext',
	#superclass : 'DMNExpression',
	#instVars : [
		'entries'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNContext class >> kind [

	^ 'context'
]

{ #category : 'accessing' }
DMNContext >> add: aDMNContextEntry [

	(aDMNContextEntry name isNotNil and: [ entries anySatisfy: [ :each | each name = aDMNContextEntry name ] ]) ifTrue: [
		self refuse: 'There are two entries ' , aDMNContextEntry name ].
	(entries isNotEmpty and: [ entries last name isNil ]) ifTrue: [ self refuse: 'An entry without a name must be the last one' ].
	^ entries add: (self own: aDMNContextEntry)
]

{ #category : 'enumerating' }
DMNContext >> children [

	^ entries
]

{ #category : 'compiling' }
DMNContext >> compilePartsWith: aDMNCompiler names: aFEELNames [

	| names |
	names := aFEELNames.
	entries do: [ :each |
			each compileWith: aDMNCompiler names: names.
			each name ifNotNil: [ names := names with: each name type: each staticType ] ]
]

{ #category : 'accessing' }
DMNContext >> entries [

	^ entries
]

{ #category : 'evaluating' }
DMNContext >> evaluateIn: aFEELScope [

	| context scope |
	context := OrderedDictionary new.
	scope := aFEELScope inner: context.
	entries do: [ :each |
			| value |
			value := each valueIn: scope.
			each name ifNil: [ ^ value ].
			context at: each name put: value ].
	^ context
]

{ #category : 'testing' }
DMNContext >> hasResult [
	"Say whether the last entry alone gives my value."

	^ entries isNotEmpty and: [ entries last name isNil ]
]

{ #category : 'initialization' }
DMNContext >> initialize [

	super initialize.
	entries := OrderedCollection new
]

{ #category : 'private' }
DMNContext >> typeOfParts [

	^ self hasResult
		  ifTrue: [ entries last staticType ]
		  ifFalse: [ FEELType contextOf: (entries collect: [ :each | each name -> each staticType ]) ]
]

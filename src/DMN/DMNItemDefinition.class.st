"
I am a type with a name that the model defines: another type with a set of allowed values, a list, a context with components, or a function.

	(model itemNamed: 'tRisk') type

Instance Variables
	typeName: the name of the type that I build on, or nil when I have components
	isCollection: whether my values are lists
	components: an OrderedCollection of DMNItemDefinition, one for each member of a context
	allowedValues: the text of unary tests for a value, or for each element of a list, or nil
	typeConstraint: the text of unary tests for the whole value, or nil
	functionParameters: the names of the types of the parameters when I am a function, or nil
	functionResult: the name of the type of its result, or nil
	type: a DMNItemType
	elementType: the DMNItemType of one element when I am a list, and my type otherwise
"
Class {
	#name : 'DMNItemDefinition',
	#superclass : 'DMNElement',
	#instVars : [
		'typeName',
		'isCollection',
		'components',
		'allowedValues',
		'typeConstraint',
		'functionParameters',
		'functionResult',
		'type',
		'elementType'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'accessing' }
DMNItemDefinition class >> kind [

	^ 'item definition'
]

{ #category : 'accessing' }
DMNItemDefinition >> addComponent: aDMNItemDefinition [

	(components anySatisfy: [ :each | each name = aDMNItemDefinition name ]) ifTrue: [
		self refuse: 'There are two components ' , aDMNItemDefinition name ].
	^ components add: (self own: aDMNItemDefinition)
]

{ #category : 'accessing' }
DMNItemDefinition >> allowedValues [

	^ allowedValues
]

{ #category : 'accessing' }
DMNItemDefinition >> allowedValues: aString [

	allowedValues := aString
]

{ #category : 'compiling' }
DMNItemDefinition >> compileWith: aDMNCompiler [
	"Read the tests of the values that I allow."

	components do: [ :each | each compileWith: aDMNCompiler ].
	self refuseCircle.
	self structureWith: aDMNCompiler.
	allowedValues ifNotNil: [ elementType addTests: (aDMNCompiler testsFor: allowedValues in: self) ].
	typeConstraint ifNotNil: [ type addTests: (aDMNCompiler testsFor: typeConstraint in: self) ]
]

{ #category : 'accessing' }
DMNItemDefinition >> components [

	^ components
]

{ #category : 'accessing' }
DMNItemDefinition >> functionFrom: someTypeNames to: aTypeName [

	functionParameters := someTypeNames.
	functionResult := aTypeName
]

{ #category : 'initialization' }
DMNItemDefinition >> initialize [

	super initialize.
	isCollection := false.
	components := OrderedCollection new
]

{ #category : 'testing' }
DMNItemDefinition >> isCollection [

	^ isCollection
]

{ #category : 'accessing' }
DMNItemDefinition >> isCollection: aBoolean [

	isCollection := aBoolean
]

{ #category : 'private' }
DMNItemDefinition >> itemBelow [
	"The definition that I give another name to, or nil."

	^ self model compiler itemNamed: typeName in: self
]

{ #category : 'compiling' }
DMNItemDefinition >> prepareWith: aDMNCompiler [
	"Make my type. It looks up the types that it builds on only when they are needed: all definitions are ready by then."

	components do: [ :each | each prepareWith: aDMNCompiler ].
	elementType := DMNItemType name: name base: [ self structureWith: aDMNCompiler ].
	type := isCollection
		        ifTrue: [ DMNItemType name: name base: [ FEELType listOf: elementType ] ]
		        ifFalse: [ elementType ]
]

{ #category : 'private' }
DMNItemDefinition >> refuseCircle [
	"A type may have members of its own type, but it cannot be its own type."

	| seen next |
	seen := IdentitySet with: self.
	next := self.
	[ (next := next itemBelow) isNil ] whileFalse: [
			(seen includes: next) ifTrue: [ self refuse: 'The type is defined by itself' ].
			seen add: next ]
]

{ #category : 'private' }
DMNItemDefinition >> structureWith: aDMNCompiler [
	"Answer the type behind my name, or behind one of my elements when I am a list."

	functionParameters ifNotNil: [
			^ FEELType
				  functionFrom: (functionParameters collect: [ :each | aDMNCompiler typeNamed: each in: self ])
				  to: (aDMNCompiler typeNamed: functionResult in: self) ].
	components ifNotEmpty: [ ^ FEELType contextOf: (components collect: [ :each | each name -> each type ]) ].
	^ aDMNCompiler typeNamed: typeName in: self
]

{ #category : 'accessing' }
DMNItemDefinition >> type [

	^ type ifNil: [ self refuse: 'The type is not ready before the model is' ]
]

{ #category : 'accessing' }
DMNItemDefinition >> typeConstraint [

	^ typeConstraint
]

{ #category : 'accessing' }
DMNItemDefinition >> typeConstraint: aString [

	typeConstraint := aString
]

{ #category : 'accessing' }
DMNItemDefinition >> typeName [

	^ typeName
]

{ #category : 'accessing' }
DMNItemDefinition >> typeName: aString [

	typeName := aString
]

"
I am a node in the graph of a model: input data, a decision, a business knowledge model or a decision service. The nodes that I require are the only names that my expression can use.

Instance Variables
	variableName: the name that stands for my value in expressions. It is my own name in most models
	typeName: the name of my type, or nil
	type: a FEELType
	informationReferences: for each value that I require, the text that points to its node, and whether that must be input data
	knowledgeReferences: the texts that point to the functions that I require
	information: the DMNNode that give me values: input data and decisions
	knowledge: the DMNNode that give me functions
	isCompiled: nil before my expression is read, false while it is read, and true after
"
Class {
	#name : 'DMNNode',
	#superclass : 'DMNElement',
	#instVars : [
		'typeName',
		'type',
		'informationReferences',
		'knowledgeReferences',
		'information',
		'knowledge',
		'isCompiled',
		'variableName'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'reading' }
DMNNode >> addDecisionReference: aString [

	informationReferences add: aString -> false
]

{ #category : 'reading' }
DMNNode >> addInputReference: aString [

	informationReferences add: aString -> true
]

{ #category : 'reading' }
DMNNode >> addKnowledgeReference: aString [

	knowledgeReferences add: aString
]

{ #category : 'private' }
DMNNode >> addTo: aDMNNode [

	(aDMNNode information includes: self) ifFalse: [ aDMNNode information add: self ]
]

{ #category : 'private' }
DMNNode >> changed [

	self model ifNotNil: [ :found | found forgetCompilation ]
]

{ #category : 'compiling' }
DMNNode >> compile [
	"Read my expression once. A function may use itself, so I may be asked again while I read it."

	isCompiled ifNotNil: [ ^ self ].
	isCompiled := false.
	self compileWith: self model compiler.
	isCompiled := true
]

{ #category : 'compiling' }
DMNNode >> compileWith: aDMNCompiler [

	type := aDMNCompiler typeNamed: typeName in: self
]

{ #category : 'evaluating' }
DMNNode >> convert: aValue in: aDMNRun [
	"Answer the value as one of my type, or nil when it is none."

	^ [ self type coerce: aValue in: aDMNRun ]
		  on: FEELFailure , ArithmeticError
		  do: [ :failure |
				  aDMNRun addProblem: (FEELProblem text: failure messageText).
				  nil ]
]

{ #category : 'compiling' }
DMNNode >> forgetCompilation [

	isCompiled := nil
]

{ #category : 'requirements' }
DMNNode >> information [
	"The input data and the decisions that I require."

	^ information
]

{ #category : 'private' }
DMNNode >> informationAt: aReference isInput: aBoolean [
	"The model says with each reference whether it means input data or a decision."

	| node |
	node := self model nodeAt: aReference for: self.
	node isInformation ifFalse: [ self refuse: 'It requires {1} as information, and that is a function' format: { node title } ].
	node isInput = aBoolean ifFalse: [
			self refuse: 'It requires {1} as {2}' format: {
					node title.
					(aBoolean
						 ifTrue: [ 'input data' ]
						 ifFalse: [ 'a decision' ]) } ].
	^ node
]

{ #category : 'initialization' }
DMNNode >> initialize [

	super initialize.
	informationReferences := OrderedCollection new.
	knowledgeReferences := OrderedCollection new.
	information := OrderedCollection new.
	knowledge := OrderedCollection new
]

{ #category : 'testing' }
DMNNode >> isDecision [

	^ false
]

{ #category : 'testing' }
DMNNode >> isInformation [
	"Say whether I stand for a value, and not for a function."

	^ true
]

{ #category : 'testing' }
DMNNode >> isInput [

	^ false
]

{ #category : 'testing' }
DMNNode >> isService [

	^ false
]

{ #category : 'requirements' }
DMNNode >> knowledge [
	"The business knowledge models and the decision services that I require."

	^ knowledge
]

{ #category : 'compiling' }
DMNNode >> names [
	"The names that my expression can use: those of the nodes that I require, and the functions of the model."

	^ (FEELNames types: (self model functions collect: [ :each | each feelType ])) inner: (self typesOf: self requirements)
]

{ #category : 'compiling' }
DMNNode >> namesOf: someNodes with: aBlock [
	"Answer a dictionary from the name of each node to what the block answers for it. The names of another model stand behind the name of the import, in a dictionary of their own."

	| own imported |
	own := OrderedDictionary new.
	imported := OrderedDictionary new.
	someNodes do: [ :each |
			| prefix |
			prefix := self model prefixOf: each.
			(prefix isEmpty
				 ifTrue: [ own ]
				 ifFalse: [ imported at: prefix ifAbsentPut: [ OrderedDictionary new ] ]) at: each variableName put: (aBlock value: each) ].
	own addAll: imported.
	^ own
]

{ #category : 'accessing' }
DMNNode >> node [

	^ self
]

{ #category : 'accessing' }
DMNNode >> qualifiedNameOf: aDMNNode [
	"The name of an element of another model has the name of the import before it."

	| prefix |
	prefix := self model prefixOf: aDMNNode.
	^ prefix isEmpty
		  ifTrue: [ aDMNNode variableName ]
		  ifFalse: [ String streamContents: [ :stream | stream << prefix << '.' << aDMNNode variableName ] ]
]

{ #category : 'requirements' }
DMNNode >> require: aDMNNode [

	aDMNNode addTo: self.
	self changed
]

{ #category : 'requirements' }
DMNNode >> requirements [

	^ information , knowledge
]

{ #category : 'requirements' }
DMNNode >> requires: aName [
	"Let my expression use the value or the function of the element with this name."

	self require: (self model nodeNamed: aName)
]

{ #category : 'reading' }
DMNNode >> resolveReferences [
	"Look for the nodes that the texts of the model point to."

	informationReferences do: [ :each | self require: (self informationAt: each key isInput: each value) ].
	knowledgeReferences do: [ :each |
		| node |
		node := self model nodeAt: each for: self.
		node isInformation ifTrue: [ self refuse: 'It requires {1} as knowledge, and that is no function' format: { node title } ].
		self require: node ]
]

{ #category : 'evaluating' }
DMNNode >> scopeIn: aDMNRun [
	"The values for my names."

	^ (FEELScope run: aDMNRun bindings: self model functions) inner:
		  (self namesOf: self requirements with: [ :each | aDMNRun valueOfNode: each ])
]

{ #category : 'accessing' }
DMNNode >> staticType [
	"What is known about the type of my value before a run."

	^ self type
]

{ #category : 'accessing' }
DMNNode >> type [
	"The type that the model gives to my value."

	self compile.
	^ type ifNil: [ FEELType any ]
]

{ #category : 'accessing' }
DMNNode >> typeName [

	^ typeName
]

{ #category : 'accessing' }
DMNNode >> typeName: aString [

	typeName := aString
]

{ #category : 'compiling' }
DMNNode >> typesOf: someNodes [

	^ (self namesOf: someNodes with: [ :each | each staticType ]) collect: [ :each |
			  each isDictionary
				  ifTrue: [ FEELType contextOf: each associations ]
				  ifFalse: [ each ] ]
]

{ #category : 'evaluating' }
DMNNode >> valueIn: aDMNRun [
	"Answer my value for the run, which keeps it."

	self subclassResponsibility
]

{ #category : 'accessing' }
DMNNode >> variableName [

	^ variableName ifNil: [ name ]
]

{ #category : 'accessing' }
DMNNode >> variableName: aString [

	variableName := aString
]

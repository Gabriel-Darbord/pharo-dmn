"
I am a model of the standard DMN: its decisions, their input data, their knowledge, the types, and the other models that it imports.

	model := DMNModel fromFile: 'loan.dmn' asFileReference.
	model evaluate: 'Approval' with: { 'Age' -> 30. 'Income' -> 2500 }.

A wrong model signals a DMNError when it is read. An expression that FEEL cannot read is no reason to refuse the model: I list it in my problems, and it gives null in a run.

I can be written in Pharo too:

	model := DMNModel named: 'Shop'.
	model addInput: 'Age' type: 'number'.
	(model addDecision: 'Ticket' type: 'string')
		requires: 'Age';
		expression: 'if Age < 18 then ""reduced"" else ""full""'.
	model evaluate: 'Ticket' with: { 'Age' -> 12 }. ""'reduced'""

Instance Variables
	namespace: a String that names the model for other models
	version: the version of the standard, such as '1.5'
	imports: the DMNImport of each other model
	items: an OrderedDictionary from names to DMNItemDefinition
	nodes: an OrderedCollection of DMNNode
	functions: a Dictionary from names to the FEELFunction objects that the program adds
	compiler: the DMNCompiler that reads the expressions, or nil when they are to be read again

"
Class {
	#name : 'DMNModel',
	#superclass : 'DMNElement',
	#instVars : [
		'namespace',
		'version',
		'imports',
		'items',
		'nodes',
		'compiler',
		'functions'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'instance creation' }
DMNModel class >> fromFile: aFileReference [
	"Read a file. The models that it imports are looked for in its folder."

	^ DMNLoader new modelFromFile: aFileReference
]

{ #category : 'instance creation' }
DMNModel class >> fromString: aString [
	"Read the XML of a model that imports no other."

	^ self fromString: aString imports: #(  )
]

{ #category : 'instance creation' }
DMNModel class >> fromString: aString imports: someStrings [
	"The strings are the XML of the models that the model may import."

	| loader |
	loader := DMNLoader new.
	someStrings do: [ :each | loader addText: each ].
	^ loader modelFrom: aString
]

{ #category : 'accessing' }
DMNModel class >> kind [

	^ 'model'
]

{ #category : 'instance creation' }
DMNModel class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'adding' }
DMNModel >> addDecision: aName type: aTypeName [

	^ self addNode: (DMNDecision new
			   name: aName;
			   typeName: aTypeName;
			   yourself)
]

{ #category : 'adding' }
DMNModel >> addFunction: aFEELFunction [
	"Every expression of mine can use the function, like those of the standard."

	self forgetCompilation.
	functions at: (FEELNames normalize: aFEELFunction name) put: aFEELFunction.
	^ aFEELFunction
]

{ #category : 'adding' }
DMNModel >> addImport: aDMNImport [

	(imports anySatisfy: [ :each | each name = aDMNImport name and: [ each name isNotEmpty ] ]) ifTrue: [
		self refuse: 'There are two imports ' , aDMNImport name ].
	^ imports add: (self own: aDMNImport)
]

{ #category : 'adding' }
DMNModel >> addInput: aName type: aTypeName [
	"The type is the name of a type of FEEL or of this model, or nil for any value."

	^ self addNode: (DMNInput new
			   name: aName;
			   typeName: aTypeName;
			   yourself)
]

{ #category : 'adding' }
DMNModel >> addItem: aDMNItemDefinition [

	(items includesKey: aDMNItemDefinition name) ifTrue: [ self refuse: 'There are two types ' , aDMNItemDefinition name ].
	self forgetCompilation.
	^ items at: aDMNItemDefinition name put: (self own: aDMNItemDefinition)
]

{ #category : 'adding' }
DMNModel >> addNode: aDMNNode [

	(nodes anySatisfy: [ :each | each name = aDMNNode name ]) ifTrue: [
		self refuse: 'There are two elements with the name ' , aDMNNode name ].
	self forgetCompilation.
	^ nodes add: (self own: aDMNNode)
]

{ #category : 'accessing' }
DMNModel >> allModels [
	"Myself and the models that I import, over any number of steps."

	| found index |
	found := OrderedCollection with: self.
	index := 1.
	[ index <= found size ] whileTrue: [
			(found at: index) imports do: [ :import | (found includes: import importedModel) ifFalse: [ found add: import importedModel ] ].
			index := index + 1 ].
	^ found
]

{ #category : 'enumerating' }
DMNModel >> children [

	^ imports , items values , nodes
]

{ #category : 'compiling' }
DMNModel >> compile [
	"Read all expressions."

	self refuseCircles.
	self compiler.
	nodes do: [ :each | each compile ]
]

{ #category : 'compiling' }
DMNModel >> compiler [
	"The types are ready before the first expression is read."

	compiler ifNotNil: [ ^ compiler ].
	compiler := DMNCompiler model: self problems: OrderedCollection new.
	items do: [ :each | each prepareWith: compiler ].
	items do: [ :each | each compileWith: compiler ].
	^ compiler
]

{ #category : 'looking up' }
DMNModel >> decisionNamed: aName [

	| node |
	node := self nodeNamed: aName.
	^ node isDecision
		  ifTrue: [ node ]
		  ifFalse: [ self refuse: '{1} is no decision' format: { node title } ]
]

{ #category : 'accessing' }
DMNModel >> decisions [

	^ nodes select: [ :each | each isDecision ]
]

{ #category : 'running' }
DMNModel >> evaluate: aName with: aDictionary [
	"Answer the value of one decision."

	^ (self runWith: aDictionary) valueOf: aName
]

{ #category : 'analysis' }
DMNModel >> faults [
	"The DMNFault of my tables: cases that no rule covers, and rules that overlap where they must not."

	^ self tables flatCollect: [ :each | each faults ]
]

{ #category : 'private' }
DMNModel >> find: aName with: aBlock seen: aSet [
	"The block looks for a name in one model. Models may import each other in a circle, and an import may have an empty name, so I remember where I was."

	(aSet includes: self) ifTrue: [ ^ nil ].
	(aBlock value: self value: aName) ifNotNil: [ :found | ^ found ].
	imports do: [ :each |
		(each localNameOf: aName) ifNotNil: [ :local |
			| seen |
			seen := local = aName
				        ifTrue: [ aSet copyWith: self ]
				        ifFalse: [ IdentitySet new ].
			(each importedModel find: local with: aBlock seen: seen) ifNotNil: [ :found | ^ found ] ] ].
	^ nil
]

{ #category : 'private' }
DMNModel >> findNodeNamed: aName [
	"Look at my own nodes first, and then behind the names of the imports."

	^ self
		  find: aName
		  with: [ :model :local | model nodes detect: [ :each | each name = local ] ifNone: [ nil ] ]
		  seen: IdentitySet new
]

{ #category : 'compiling' }
DMNModel >> forgetCompilation [

	compiler := nil.
	nodes do: [ :each | each forgetCompilation ]
]

{ #category : 'accessing' }
DMNModel >> functions [

	^ functions
]

{ #category : 'accessing' }
DMNModel >> imports [

	^ imports
]

{ #category : 'looking up' }
DMNModel >> informationNamed: aName [
	"Answer the input data or the decision with the name."

	| node |
	node := self nodeNamed: aName.
	^ node isInformation
		  ifTrue: [ node ]
		  ifFalse: [ self refuse: '{1} takes no value' format: { node title } ]
]

{ #category : 'initialization' }
DMNModel >> initialize [

	super initialize.
	imports := OrderedCollection new.
	items := OrderedDictionary new.
	nodes := OrderedCollection new.
	functions := Dictionary new
]

{ #category : 'accessing' }
DMNModel >> inputs [

	^ nodes select: [ :each | each isInput ]
]

{ #category : 'looking up' }
DMNModel >> itemAt: aName [
	"Answer the DMNItemDefinition of my own with the name, or nil."

	^ items at: aName ifAbsent: [ nil ]
]

{ #category : 'looking up' }
DMNModel >> itemNamed: aName [
	"Answer the DMNItemDefinition, or nil. A type of an imported model has the name of the import before its own."

	^ self find: aName with: [ :model :local | model itemAt: local ] seen: IdentitySet new
]

{ #category : 'accessing' }
DMNModel >> items [
	"The DMNItemDefinition of my types."

	^ items values
]

{ #category : 'accessing' }
DMNModel >> knowledgeModels [

	^ nodes reject: [ :each | each isInformation or: [ each isService ] ]
]

{ #category : 'accessing' }
DMNModel >> model [

	^ self
]

{ #category : 'private' }
DMNModel >> modelAt: aNamespace [

	aNamespace = namespace ifTrue: [ ^ self ].
	^ imports detect: [ :each | each namespace = aNamespace ] ifFound: [ :each | each importedModel ] ifNone: [ nil ]
]

{ #category : 'accessing' }
DMNModel >> namespace [

	^ namespace
]

{ #category : 'accessing' }
DMNModel >> namespace: aString [

	namespace := aString
]

{ #category : 'running' }
DMNModel >> newRun [
	"Answer a run without values for the inputs."

	self compile.
	^ DMNRun model: self
]

{ #category : 'looking up' }
DMNModel >> nodeAt: aReference for: aDMNElement [
	"The reference is # and an id, with the namespace of an imported model before it."

	| index target |
	index := aReference indexOf: $#.
	index = 0 ifTrue: [ aDMNElement refuse: 'The reference {1} has no #' format: { aReference } ].
	target := index = 1
		          ifTrue: [ self ]
		          ifFalse: [ self modelAt: (aReference first: index - 1) ].
	^ (target ifNotNil: [ target nodeWithId: (aReference allButFirst: index) ]) ifNil: [
		  aDMNElement refuse: 'There is no element for the reference ' , aReference ]
]

{ #category : 'looking up' }
DMNModel >> nodeNamed: aName [
	"Answer the element with the name. An element of an imported model has the name of the import before its own, or no more than its own name when that is enough."

	^ (self findNodeNamed: aName) ifNil: [
		  (self allModels flatCollect: [ :each | each nodes ])
			  detect: [ :each | each name = aName ]
			  ifNone: [ self refuse: 'There is no element with the name ' , aName ] ]
]

{ #category : 'looking up' }
DMNModel >> nodeWithId: aString [

	^ nodes detect: [ :each | each id = aString ] ifNone: [ nil ]
]

{ #category : 'accessing' }
DMNModel >> nodes [

	^ nodes
]

{ #category : 'looking up' }
DMNModel >> prefixOf: aDMNNode [
	"The name of the import that the node comes from. It is empty for my own nodes."

	aDMNNode model == self ifTrue: [ ^ '' ].
	^ imports detect: [ :each | each importedModel == aDMNNode model ] ifFound: [ :each | each name ] ifNone: [ '' ]
]

{ #category : 'accessing' }
DMNModel >> problems [
	"The FEELProblem of each expression that FEEL cannot read. Such an expression gives null in a run."

	self compile.
	^ compiler problems
]

{ #category : 'compiling' }
DMNModel >> refuseCircles [
	"A decision cannot need its own value. A function may use itself, and the limits of the run stop it when it never ends."

	| finished |
	finished := IdentitySet new.
	nodes do: [ :each | self visit: each finished: finished path: OrderedCollection new ]
]

{ #category : 'reading' }
DMNModel >> resolveReferences [

	nodes do: [ :each | each resolveReferences ]
]

{ #category : 'running' }
DMNModel >> runWith: aDictionary [
	"Answer a run for the values. The dictionary, or a collection of associations, goes from the names of the inputs to their values. The run finds the value of a decision when you ask for it."

	^ self newRun
		  atAll: aDictionary;
		  yourself
]

{ #category : 'accessing' }
DMNModel >> services [

	^ nodes select: [ :each | each isService ]
]

{ #category : 'analysis' }
DMNModel >> tables [
	"The decision tables of my decisions and functions, without those of the models that I import."

	^ nodes flatCollect: [ :each | each tables ]
]

{ #category : 'printing' }
DMNModel >> title [

	^ name ifNil: [ 'the model' ] ifNotNil: [ 'the model ' , name ]
]

{ #category : 'accessing' }
DMNModel >> version [
	"The version of the standard, or nil for a model that is written in Pharo."

	^ version
]

{ #category : 'accessing' }
DMNModel >> version: aString [

	version := aString
]

{ #category : 'private' }
DMNModel >> visit: aDMNNode finished: aSet path: someNodes [

	(aSet includes: aDMNNode) ifTrue: [ ^ self ].
	(someNodes includes: aDMNNode) ifTrue: [
		aDMNNode refuse: 'It needs its own value, over {1}' format: { (', ' join: (someNodes collect: [ :each | each name ])) } ].
	someNodes add: aDMNNode.
	aDMNNode information do: [ :each | self visit: each finished: aSet path: someNodes ].
	someNodes removeLast.
	aSet add: aDMNNode
]

"
I read the XML of a model and make its elements. I refuse what the standard does not allow, and the DMNError names the element.

Instance Variables
	model: the DMNModel that I fill
	loader: the DMNLoader that finds the imported models
	depth: how many elements are open around the current one
	ids: a Dictionary from the ids to their elements
	language: the expression language of the whole model, or nil for FEEL
"
Class {
	#name : 'DMNReader',
	#superclass : 'Object',
	#instVars : [
		'model',
		'loader',
		'depth',
		'ids',
		'language'
	],
	#classInstVars : [
		'expressionReaders'
	],
	#category : 'DMN-Reading',
	#package : 'DMN',
	#tag : 'Reading'
}

{ #category : 'accessing' }
DMNReader class >> expressionReaders [
	"The elements that are expressions, and the method that reads each."

	^ expressionReaders ifNil: [
			  expressionReaders := {
				                       ('literalExpression' -> #readLiteral:in:).
				                       ('invocation' -> #readInvocation:in:).
				                       ('decisionTable' -> #readTable:in:).
				                       ('context' -> #readContext:in:).
				                       ('functionDefinition' -> #readFunction:in:).
				                       ('relation' -> #readRelation:in:).
				                       ('list' -> #readList:in:).
				                       ('for' -> #readIteration:in:).
				                       ('some' -> #readIteration:in:).
				                       ('every' -> #readIteration:in:).
				                       ('conditional' -> #readConditional:in:).
				                       ('filter' -> #readFilter:in:) } asDictionary ]
]

{ #category : 'accessing' }
DMNReader class >> maximumDepth [
	"How many elements may stand inside of each other."

	^ 100
]

{ #category : 'accessing' }
DMNReader class >> maximumSize [
	"The largest text that I read, in characters."

	^ 10000000
]

{ #category : 'accessing' }
DMNReader class >> repeatedParts [
	"The elements that may stand many times in the element around them."

	^ #( 'import' 'itemDefinition' 'elementCollection' 'decision' 'businessKnowledgeModel' 'decisionService' 'knowledgeSource'
	     'performanceIndicator' 'organizationUnit' 'group' 'textAnnotation' 'association' 'informationRequirement'
	     'knowledgeRequirement' 'authorityRequirement' 'supportedObjective' 'impactedPerformanceIndicator'
	     'decisionMaker' 'decisionOwner' 'usingProcess' 'usingTask' 'itemComponent' 'parameters' 'binding' 'input' 'output' 'annotation'
	     'rule' 'inputEntry' 'outputEntry' 'annotationEntry' 'contextEntry' 'formalParameter' 'column' 'row' 'expressions'
	     'outputDecision' 'encapsulatedDecision' 'inputDecision' 'inputData' )
]

{ #category : 'accessing' }
DMNReader class >> versions [
	"The namespaces of the standard, and the version that each belongs to."

	^ {
		  ('http://www.omg.org/spec/DMN/20180521/MODEL/' -> '1.2').
		  ('https://www.omg.org/spec/DMN/20191111/MODEL/' -> '1.3').
		  ('https://www.omg.org/spec/DMN/20211108/MODEL/' -> '1.4').
		  ('https://www.omg.org/spec/DMN/20230324/MODEL/' -> '1.5') } asDictionary
]

{ #category : 'private' }
DMNReader >> attribute: aString of: anXMLElement for: aDMNElement [
	"Answer the value of an attribute that must be there."

	^ anXMLElement attributeAt: aString ifAbsent: [
			  aDMNElement refuse: 'The element {1} has no {2}' format: {
					  anXMLElement localName.
					  aString } ]
]

{ #category : 'private' }
DMNReader >> choice: aString of: anXMLElement from: someStrings for: aDMNElement [
	"Answer the value of an attribute, which must be one of the strings. The first one is the value when the attribute is not there."

	| value |
	value := anXMLElement attributeAt: aString ifAbsent: [ someStrings first ].
	(someStrings includes: value) ifFalse: [
			aDMNElement refuse: 'The {1} is {2}, and must be one of {3}' format: {
					aString.
					value.
					(', ' join: (someStrings reject: [ :each | each isNil ])) } ].
	^ value
]

{ #category : 'reading' }
DMNReader >> headFrom: aString [
	"Read only what stands in the first element: enough to know the namespace of the model."

	self readHead: (self rootOf: aString).
	^ model
]

{ #category : 'initialization' }
DMNReader >> initialize [

	super initialize.
	depth := 0.
	ids := Dictionary new.
	model := DMNModel new
]

{ #category : 'private' }
DMNReader >> knowledgePartFor: aDMNNode [

	^ 'knowledgeRequirement' -> [ :each |
		  self
			  readRequirement: each
			  of: aDMNNode
			  parts: { ('requiredKnowledge' -> [ :reference | aDMNNode addKnowledgeReference: reference ]) } ]
]

{ #category : 'reading expressions' }
DMNReader >> languageOf: anXMLElement [
	"Answer nil for FEEL. Each version of the standard has its own name for FEEL, and all of them hold this word."

	| found |
	found := anXMLElement attributeAt: 'expressionLanguage' ifAbsent: [ language ].
	^ (found isNil or: [ found isEmpty or: [ found includesSubstring: 'FEEL' caseSensitive: false ] ]) ifFalse: [ found ]
]

{ #category : 'initialization' }
DMNReader >> loader: aDMNLoader [

	loader := aDMNLoader
]

{ #category : 'reading' }
DMNReader >> modelFrom: aString [

	self readModel: (self rootOf: aString).
	^ model
]

{ #category : 'private' }
DMNReader >> name: aString of: anXMLElement for: aDMNElement [
	"Answer the value of an attribute that holds a name."

	| name |
	name := FEELNames normalize: (self attribute: aString of: anXMLElement for: aDMNElement).
	name ifEmpty: [
			aDMNElement refuse: 'The {2} of the element {1} is empty' format: {
					anXMLElement localName.
					aString } ].
	^ name
]

{ #category : 'private' }
DMNReader >> new: aClass in: aDMNElement [

	^ aClass new
		  owner: aDMNElement;
		  yourself
]

{ #category : 'private' }
DMNReader >> read: anXMLElement as: aDMNElement attributes: someNames parts: someAssociations [
	"Read the attributes that every element has, check the others, and give each element inside to the block for its name. Refuse what the standard does not know there: a word with a wrong letter must not change the meaning in silence."

	| parts seen |
	depth := depth + 1.
	depth > self class maximumDepth ifTrue: [ aDMNElement refuse: 'It has too many elements inside of each other' ].
	self readAttributes: someNames of: anXMLElement for: aDMNElement.
	parts := someAssociations asDictionary.
	seen := Set new.
	anXMLElement elements do: [ :each |
			each namespaceURI = anXMLElement namespaceURI ifTrue: [
					self
						readPart: each
						of: aDMNElement
						with: parts
						seen: seen ] ].
	depth := depth - 1.
	^ aDMNElement
]

{ #category : 'reading expressions' }
DMNReader >> read: anXMLElement asExpression: aDMNExpression attributes: someNames parts: someAssociations [

	aDMNExpression typeName: (self type: 'typeRef' of: anXMLElement).
	^ self
		  read: anXMLElement
		  as: aDMNExpression
		  attributes: #( 'typeRef' ) , someNames
		  parts: someAssociations
]

{ #category : 'private' }
DMNReader >> readAttributes: someNames of: anXMLElement for: aDMNElement [
	"An attribute with a prefix belongs to the program that wrote the file."

	anXMLElement attributeNodes do: [ :each |
		each prefix isEmpty ifTrue: [
			(self readCommonAttribute: each for: aDMNElement) ifFalse: [
				(someNames includes: each name) ifFalse: [
					aDMNElement refuse: 'The attribute {1} does not belong there' format: { each name } ] ] ] ]
]

{ #category : 'reading expressions' }
DMNReader >> readBinding: anXMLElement in: aDMNElement [

	| entry |
	entry := self new: DMNContextEntry in: aDMNElement.
	self
		read: anXMLElement
		as: entry
		attributes: #(  )
		parts: {
				('parameter' -> [ :each |
					 | parameter |
					 parameter := self readEntry: each in: entry.
					 entry
						 name: parameter name;
						 typeName: parameter typeName ]).
				('expression' -> [ :each | entry expression: (self readExpression: each in: entry) ]) }.
	entry name ifNil: [ aDMNElement refuse: 'A binding has no parameter' ].
	^ entry
]

{ #category : 'reading expressions' }
DMNReader >> readChild: anXMLElement in: aDMNExpression [
	"Answer the expression inside of an element such as then or in."

	| holder |
	holder := self new: DMNContextEntry in: aDMNExpression.
	self
		read: anXMLElement
		as: holder
		attributes: #( 'typeRef' )
		parts: { ('expression' -> [ :each | holder expression: (self readExpression: each in: aDMNExpression) ]) }.
	holder expression ifNil: [ aDMNExpression refuse: 'The element {1} holds no expression' format: { anXMLElement localName } ].
	holder expression typeName ifNil: [ holder expression typeName: (self type: 'typeRef' of: anXMLElement) ].
	^ holder expression
]

{ #category : 'reading expressions' }
DMNReader >> readChildren: someNames of: anXMLElement for: aDMNExpression attributes: someAttributes [
	"Answer the expressions inside of the elements with the names, which must all be there."

	| found |
	found := Dictionary new.
	self
		read: anXMLElement
		asExpression: aDMNExpression
		attributes: someAttributes
		parts: (someNames collect: [ :name | name -> [ :each | found at: name put: (self readChild: each in: aDMNExpression) ] ]).
	^ someNames collect: [ :name | found at: name ifAbsent: [ aDMNExpression refuse: 'It has no part {1}' format: { name } ] ]
]

{ #category : 'private' }
DMNReader >> readCommonAttribute: anXMLAttribute for: aDMNElement [
	"Read an attribute that every element may have, and say whether it was one."

	| value |
	value := anXMLAttribute value.
	anXMLAttribute name = 'label' ifTrue: [
		aDMNElement label: value.
		^ true ].
	anXMLAttribute name = 'id' ifFalse: [ ^ false ].
	ids at: value ifPresent: [ :other | aDMNElement refuse: 'The id {1} belongs to {2} already' format: { value. other path } ].
	ids at: value put: aDMNElement.
	aDMNElement id: value.
	^ true
]

{ #category : 'reading expressions' }
DMNReader >> readConditional: anXMLElement in: aDMNElement [

	| conditional parts |
	conditional := self new: DMNConditional in: aDMNElement.
	parts := self
		         readChildren: #( 'if' 'then' 'else' )
		         of: anXMLElement
		         for: conditional
		         attributes: #(  ).
	^ conditional
		  if: parts first then: parts second else: parts third;
		  yourself
]

{ #category : 'reading expressions' }
DMNReader >> readContext: anXMLElement in: aDMNElement [

	| context |
	context := self new: DMNContext in: aDMNElement.
	^ self
		  read: anXMLElement
		  asExpression: context
		  attributes: #(  )
		  parts: { ('contextEntry' -> [ :each | context add: (self readContextEntry: each in: context) ]) }
]

{ #category : 'reading expressions' }
DMNReader >> readContextEntry: anXMLElement in: aDMNElement [

	| entry |
	entry := self new: DMNContextEntry in: aDMNElement.
	self
		read: anXMLElement
		as: entry
		attributes: #(  )
		parts: {
				('variable' -> [ :each |
					 | variable |
					 variable := self readEntry: each in: entry.
					 entry
						 name: variable name;
						 typeName: variable typeName ]).
				('expression' -> [ :each | entry expression: (self readExpression: each in: entry) ]) }.
	^ entry
]

{ #category : 'reading' }
DMNReader >> readDecision: anXMLElement [

	self readNode: anXMLElement as: DMNDecision parts: [ :decision |
			{
				('question' -> [ :each | decision question: each contentString ]).
				('allowedAnswers' -> [ :each | decision allowedAnswers: each contentString ]).
				('informationRequirement' -> [ :each | self readInformationRequirement: each of: decision ]).
				(self knowledgePartFor: decision).
				('expression' -> [ :each | decision expression: (self readExpression: each in: decision) ]) } , (self unusedParts:
				 #( 'authorityRequirement' 'supportedObjective' 'impactedPerformanceIndicator' 'decisionMaker' 'decisionOwner' 'usingProcess'
				    'usingTask' )) ]
]

{ #category : 'private' }
DMNReader >> readEntry: anXMLElement in: aDMNElement [
	"Read an element with a name and a type: a variable, a parameter or a column."

	| entry |
	entry := self new: DMNContextEntry in: aDMNElement.
	self
		read: anXMLElement
		as: entry
		attributes: #( 'name' 'typeRef' )
		parts: #(  ).
	^ entry
		  name: (self name: 'name' of: anXMLElement for: entry);
		  typeName: (self type: 'typeRef' of: anXMLElement);
		  yourself
]

{ #category : 'reading expressions' }
DMNReader >> readExpression: anXMLElement in: aDMNElement [

	^ self perform: (self class expressionReaders at: anXMLElement localName) with: anXMLElement with: aDMNElement
]

{ #category : 'reading expressions' }
DMNReader >> readFilter: anXMLElement in: aDMNElement [

	| filter parts |
	filter := self new: DMNFilter in: aDMNElement.
	parts := self
		         readChildren: #( 'in' 'match' )
		         of: anXMLElement
		         for: filter
		         attributes: #(  ).
	^ filter
		  list: parts first condition: parts second;
		  yourself
]

{ #category : 'reading expressions' }
DMNReader >> readFunction: anXMLElement in: aDMNElement [

	| function |
	function := self new: DMNFunctionDefinition in: aDMNElement.
	function kind: (self
			 choice: 'kind'
			 of: anXMLElement
			 from: #( 'FEEL' 'Java' 'PMML' )
			 for: function).
	^ self
		  read: anXMLElement
		  asExpression: function
		  attributes: #( 'kind' )
		  parts: {
				  ('formalParameter' -> [ :each | function addParameter: (self readEntry: each in: function) ]).
				  ('expression' -> [ :each | function body: (self readExpression: each in: function) ]) }
]

{ #category : 'private' }
DMNReader >> readFunctionItem: anXMLElement for: aDMNItemDefinition [

	| types |
	types := OrderedCollection new.
	self
		read: anXMLElement
		as: (self new: DMNElement in: aDMNItemDefinition)
		attributes: #( 'outputTypeRef' )
		parts: { ('parameters' -> [ :each | types add: (self readEntry: each in: aDMNItemDefinition) typeName ]) }.
	aDMNItemDefinition functionFrom: types to: (self type: 'outputTypeRef' of: anXMLElement)
]

{ #category : 'private' }
DMNReader >> readHead: anXMLElement [

	anXMLElement localName = 'definitions' ifFalse: [
		model refuse: 'The first element must be definitions, and not ' , anXMLElement localName ].
	model version: (self class versions
			 at: anXMLElement namespaceURI
			 ifAbsent: [
			 model refuse: 'I read DMN 1.2 to 1.5, and the namespace of this text is {1}' format: { anXMLElement namespaceURI } ]).
	model name: (self name: 'name' of: anXMLElement for: model).
	model namespace: (self attribute: 'namespace' of: anXMLElement for: model)
]

{ #category : 'reading expressions' }
DMNReader >> readHitPolicy: anXMLElement for: aDMNDecisionTable [

	| name aggregation |
	name := self
		        choice: 'hitPolicy'
		        of: anXMLElement
		        from: #( 'UNIQUE' 'FIRST' 'PRIORITY' 'ANY' 'COLLECT' 'RULE ORDER' 'OUTPUT ORDER' )
		        for: aDMNDecisionTable.
	aggregation := self
		               choice: 'aggregation'
		               of: anXMLElement
		               from: #( nil 'SUM' 'COUNT' 'MIN' 'MAX' )
		               for: aDMNDecisionTable.
	aggregation ifNil: [ ^ name ].
	name = 'COLLECT' ifFalse: [ aDMNDecisionTable refuse: 'The aggregation {1} needs the hit policy COLLECT' format: { aggregation } ].
	^ '{1} {2}' format: {
			  name.
			  aggregation }
]

{ #category : 'reading' }
DMNReader >> readImport: anXMLElement [
	"Another kind of import, such as XML Schema, gives types in a language that I do not read. It is of no use here, and an element that needs it is refused."

	| import |
	import := self new: DMNImport in: model.
	import name: (FEELNames normalize: (self attribute: 'name' of: anXMLElement for: import)).
	self
		read: anXMLElement
		as: import
		attributes: #( 'name' 'namespace' 'locationURI' 'importType' )
		parts: #(  ).
	import
		namespace: (self attribute: 'namespace' of: anXMLElement for: import);
		location: (anXMLElement attributeAt: 'locationURI' ifAbsent: [ nil ]).
	(self class versions includesKey: (self attribute: 'importType' of: anXMLElement for: import)) ifFalse: [ ^ self ].
	import importedModel: (loader modelFor: import).
	model addImport: import
]

{ #category : 'reading' }
DMNReader >> readInformationRequirement: anXMLElement of: aDMNDecision [

	self readRequirement: anXMLElement of: aDMNDecision parts: {
			('requiredDecision' -> [ :reference | aDMNDecision addDecisionReference: reference ]).
			('requiredInput' -> [ :reference | aDMNDecision addInputReference: reference ]) }
]

{ #category : 'reading' }
DMNReader >> readInput: anXMLElement [

	self readNode: anXMLElement as: DMNInput parts: [ :input | #(  ) ]
]

{ #category : 'reading expressions' }
DMNReader >> readInputColumn: anXMLElement in: aDMNDecisionTable [

	| column |
	column := self new: DMNInputColumn in: aDMNDecisionTable.
	self
		read: anXMLElement
		as: column
		attributes: #(  )
		parts: {
				('inputExpression' -> [ :each | column expression: (self readLiteral: each in: column) ]).
				('inputValues' -> [ :each | column values: (self readTests: each for: column) ]) }.
	column expression ifNil: [ aDMNDecisionTable refuse: 'An input has no expression' ].
	^ column
]

{ #category : 'reading expressions' }
DMNReader >> readInvocation: anXMLElement in: aDMNElement [

	| invocation |
	invocation := self new: DMNInvocation in: aDMNElement.
	self
		read: anXMLElement
		asExpression: invocation
		attributes: #(  )
		parts: {
				('expression' -> [ :each | invocation function: (self readExpression: each in: invocation) ]).
				('binding' -> [ :each | invocation add: (self readBinding: each in: invocation) ]) }.
	invocation function ifNil: [ invocation refuse: 'It does not say which function it calls' ].
	^ invocation
]

{ #category : 'reading' }
DMNReader >> readItem: anXMLElement in: aDMNElement [

	| item |
	item := self new: DMNItemDefinition in: aDMNElement.
	item
		name: (self name: 'name' of: anXMLElement for: item);
		isCollection: (#( 'true' '1' ) includes: (self
						  choice: 'isCollection'
						  of: anXMLElement
						  from: #( 'false' 'true' '0' '1' )
						  for: item)).
	self
		read: anXMLElement
		as: item
		attributes: #( 'name' 'typeLanguage' 'isCollection' )
		parts: {
				('typeRef' -> [ :each | item typeName: (self typeName: each contentString) ]).
				('allowedValues' -> [ :each | item allowedValues: (self readTests: each for: item) ]).
				('typeConstraint' -> [ :each | item typeConstraint: (self readTests: each for: item) ]).
				('itemComponent' -> [ :each | item addComponent: (self readItem: each in: item) ]).
				('functionItem' -> [ :each | self readFunctionItem: each for: item ]) }.
	(item typeName isNotNil and: [ item components isNotEmpty ]) ifTrue: [ item refuse: 'It has both a type and components' ].
	^ item
]

{ #category : 'reading expressions' }
DMNReader >> readIteration: anXMLElement in: aDMNElement [

	| iteration parts result |
	iteration := self new: DMNIteration in: aDMNElement.
	result := anXMLElement localName = 'for'
		          ifTrue: [ 'return' ]
		          ifFalse: [ 'satisfies' ].
	parts := self
		         readChildren: {
				         'in'.
				         result }
		         of: anXMLElement
		         for: iteration
		         attributes: #( 'iteratorVariable' ).
	^ iteration
		  kind: anXMLElement localName
		  variable: (self name: 'iteratorVariable' of: anXMLElement for: iteration)
		  domain: parts first
		  body: parts second;
		  yourself
]

{ #category : 'reading' }
DMNReader >> readKnowledgeModel: anXMLElement [

	self readNode: anXMLElement as: DMNKnowledgeModel parts: [ :knowledge |
			{
				('encapsulatedLogic' -> [ :each | knowledge function: (self readFunction: each in: knowledge) ]).
				(self knowledgePartFor: knowledge) } , (self unusedParts: #( 'authorityRequirement' )) ]
]

{ #category : 'reading expressions' }
DMNReader >> readList: anXMLElement in: aDMNElement [

	| list |
	list := self new: DMNList in: aDMNElement.
	^ self
		  read: anXMLElement
		  asExpression: list
		  attributes: #(  )
		  parts: { ('expressions' -> [ :each | list add: (self readExpression: each in: list) ]) }
]

{ #category : 'reading expressions' }
DMNReader >> readLiteral: anXMLElement in: aDMNElement [

	| literal |
	literal := self new: DMNLiteral in: aDMNElement.
	literal
		text: '';
		language: (self languageOf: anXMLElement).
	^ self
		  read: anXMLElement
		  asExpression: literal
		  attributes: #( 'expressionLanguage' )
		  parts: {
				  ('text' -> [ :each | literal text: each contentString ]).
				  ('importedValues' -> [ :each | literal language: 'imported values' ]) }
]

{ #category : 'reading' }
DMNReader >> readModel: anXMLElement [

	self readHead: anXMLElement.
	language := anXMLElement attributeAt: 'expressionLanguage' ifAbsent: [ nil ].
	loader add: model.
	self
		read: anXMLElement
		as: model
		attributes: #( 'name' 'expressionLanguage' 'typeLanguage' 'namespace' 'exporter' 'exporterVersion' )
		parts: {
				('import' -> [ :each | self readImport: each ]).
				('itemDefinition' -> [ :each | model addItem: (self readItem: each in: model) ]).
				('inputData' -> [ :each | self readInput: each ]).
				('decision' -> [ :each | self readDecision: each ]).
				('businessKnowledgeModel' -> [ :each | self readKnowledgeModel: each ]).
				('decisionService' -> [ :each | self readService: each ]) }
			,
			(self unusedParts:
					 #( 'knowledgeSource' 'performanceIndicator' 'organizationUnit' 'group' 'textAnnotation' 'association'
					    'elementCollection' ))
]

{ #category : 'private' }
DMNReader >> readNode: anXMLElement as: aClass parts: aBlock [
	"The block answers what to do with the parts that are particular to the kind of node."

	| node |
	node := self new: aClass in: model.
	node name: (self name: 'name' of: anXMLElement for: node).
	self
		read: anXMLElement
		as: node
		attributes: #( 'name' )
		parts: { ('variable' -> [ :each |
				 | variable |
				 variable := self readEntry: each in: node.
				 node
					 variableName: variable name;
					 typeName: variable typeName ]) } , (aBlock value: node).
	model addNode: node
]

{ #category : 'reading expressions' }
DMNReader >> readOutputColumn: anXMLElement in: aDMNDecisionTable [

	| column |
	column := self new: DMNOutputColumn in: aDMNDecisionTable.
	column typeName: (self type: 'typeRef' of: anXMLElement).
	self
		read: anXMLElement
		as: column
		attributes: #( 'name' 'typeRef' )
		parts: {
				('outputValues' -> [ :each | column values: (self readTests: each for: column) ]).
				('defaultOutputEntry' -> [ :each | column default: (self readLiteral: each in: column) ]) }.
	column name: (self typeName: (FEELNames normalize: (anXMLElement attributeAt: 'name' ifAbsent: [ '' ]))).
	^ column
]

{ #category : 'private' }
DMNReader >> readPart: anXMLElement of: aDMNElement with: aDictionary seen: aSet [

	| name key |
	name := anXMLElement localName.
	name = 'extensionElements' ifTrue: [ ^ self ].
	name = 'description' ifTrue: [ ^ aDMNElement description: anXMLElement contentString ].
	key := name.
	(self class expressionReaders includesKey: name) ifTrue: [
			key := (aDictionary includesKey: 'expressions')
				       ifTrue: [ 'expressions' ]
				       ifFalse: [ 'expression' ] ].
	((aSet includes: key) and: [ (self class repeatedParts includes: key) not ]) ifTrue: [
		aDMNElement refuse: 'It holds {1} twice' format: { name } ].
	aSet add: key.
	(aDictionary at: key ifAbsent: [ aDMNElement refuse: 'The element {1} does not belong there' format: { name } ]) value:
		anXMLElement
]

{ #category : 'reading expressions' }
DMNReader >> readRelation: anXMLElement in: aDMNElement [

	| relation |
	relation := self new: DMNRelation in: aDMNElement.
	^ self
		  read: anXMLElement
		  asExpression: relation
		  attributes: #(  )
		  parts: {
				  ('column' -> [ :each | relation addColumn: (self readEntry: each in: relation) ]).
				  ('row' -> [ :each | relation addRow: (self readList: each in: relation) elements asArray ]) }
]

{ #category : 'private' }
DMNReader >> readRequirement: anXMLElement of: aDMNNode parts: someAssociations [
	"Each part is the name of an element and a block that takes its reference. Only one of them may stand there."

	| found |
	found := OrderedCollection new.
	self
		read: anXMLElement
		as: (self new: DMNElement in: aDMNNode)
		attributes: #(  )
		parts: (someAssociations collect: [ :part |
				 part key -> [ :each | found add: part value -> (self referenceIn: each for: aDMNNode) ] ]).
	found ifEmpty: [ aDMNNode refuse: 'The element {1} does not say what is required' format: { anXMLElement localName } ].
	found size > 1 ifTrue: [ aDMNNode refuse: 'The element {1} requires two things at once' format: { anXMLElement localName } ].
	found first key value: found first value
]

{ #category : 'reading expressions' }
DMNReader >> readRule: anXMLElement in: aDMNDecisionTable [
	"Many editors leave a cell empty when it takes every value."

	| rule conditions results annotations |
	rule := self new: DMNRule in: aDMNDecisionTable.
	rule number: aDMNDecisionTable rules size + 1.
	conditions := OrderedCollection new.
	results := OrderedCollection new.
	annotations := OrderedCollection new.
	self
		read: anXMLElement
		as: rule
		attributes: #(  )
		parts: {
				('inputEntry' -> [ :each |
					 | text |
					 text := self readTests: each for: rule.
					 conditions add: (text trimBoth ifEmpty: [ '-' ] ifNotEmpty: [ text ]) ]).
				('outputEntry' -> [ :each | results add: (self readLiteral: each in: rule) ]).
				('annotationEntry' -> [ :each | annotations add: each contentString trimBoth ]) }.
	rule
		conditions: conditions results: results;
		annotations: annotations asArray.
	aDMNDecisionTable addRule: rule
]

{ #category : 'reading' }
DMNReader >> readService: anXMLElement [

	self readNode: anXMLElement as: DMNService parts: [ :service |
			{
				('outputDecision' -> [ :each | service addOutputReference: (self referenceIn: each for: service) ]).
				('encapsulatedDecision' -> [ :each | service addEncapsulatedReference: (self referenceIn: each for: service) ]).
				('inputDecision' -> [ :each | service addInputDecisionReference: (self referenceIn: each for: service) ]).
				('inputData' -> [ :each | service addInputDataReference: (self referenceIn: each for: service) ]) } ]
]

{ #category : 'reading expressions' }
DMNReader >> readTable: anXMLElement in: aDMNElement [

	| table |
	table := self new: DMNDecisionTable in: aDMNElement.
	table hitPolicy: (self readHitPolicy: anXMLElement for: table).
	self
		choice: 'preferredOrientation'
		of: anXMLElement
		from: #( 'Rule-as-Row' 'Rule-as-Column' 'CrossTable' )
		for: table.
	table outputLabel: (anXMLElement attributeAt: 'outputLabel' ifAbsent: [ nil ]).
	self
		read: anXMLElement
		asExpression: table
		attributes: #( 'hitPolicy' 'aggregation' 'preferredOrientation' 'outputLabel' )
		parts: {
				('input' -> [ :each | table addInput: (self readInputColumn: each in: table) ]).
				('output' -> [ :each | table addOutput: (self readOutputColumn: each in: table) ]).
				('annotation' -> [ :each | table annotations add: (each attributeAt: 'name' ifAbsent: [ '' ]) ]).
				('rule' -> [ :each | self readRule: each in: table ]) }.
	table validate.
	^ table
]

{ #category : 'private' }
DMNReader >> readTests: anXMLElement for: aDMNElement [
	"Answer the text of unary tests."

	| text |
	text := ''.
	self
		read: anXMLElement
		as: (self new: DMNLiteral in: aDMNElement)
		attributes: #( 'expressionLanguage' 'typeRef' )
		parts: { ('text' -> [ :each | text := each contentString ]) }.
	^ text
]

{ #category : 'private' }
DMNReader >> referenceIn: anXMLElement for: aDMNElement [

	^ self attribute: 'href' of: anXMLElement for: aDMNElement
]

{ #category : 'private' }
DMNReader >> rootOf: aString [
	"A document type can name other files, and can make a short text very long. No model needs one."

	| document |
	(aString includesSubstring: '<!DOCTYPE') ifTrue: [ model refuse: 'The XML holds a document type, and I read none' ].
	document := [
		            (XMLDOMParser on: aString)
			            decodesCharacters: false;
			            documentReadLimit: self class maximumSize;
			            parseDocument ]
		            on: XMLException
		            do: [ :error | model refuse: 'The text is no XML: ' , error messageText ].
	^ document root ifNil: [ model refuse: 'The text holds no XML' ]
]

{ #category : 'private' }
DMNReader >> type: aString of: anXMLElement [
	"Answer the name of a type, or nil."

	^ self typeName: (anXMLElement attributeAt: aString ifAbsent: [ '' ])
]

{ #category : 'private' }
DMNReader >> typeName: aString [

	| name |
	name := aString trimBoth.
	^ name isEmpty ifFalse: [ name ]
]

{ #category : 'private' }
DMNReader >> unusedParts: someNames [
	"These elements tell a person something, and change no value."

	^ someNames collect: [ :each | each -> [ :xml | nil ] ]
]

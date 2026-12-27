"
I am a decision table. Each rule tests the inputs and gives the outputs.

I can be written in Pharo and run without a model:

	table := DMNDecisionTable new.
	table
		hitPolicy: 'UNIQUE';
		input: 'Age';
		input: 'Member';
		output: 'Price';
		rule: #( '< 18' '-' ) gives: #( '5' );
		rule: #( '>= 18' 'true' ) gives: #( '8' );
		rule: #( '>= 18' 'false' ) gives: #( '10' ).
	(table runWith: { 'Age' -> 40. 'Member' -> true }) value ""8""

Instance Variables
	inputs: an OrderedCollection of DMNInputColumn
	outputs: an OrderedCollection of DMNOutputColumn
	rules: an OrderedCollection of DMNRule
	hitPolicy: a DMNHitPolicy
	annotations: the names of the columns for remarks
	outputLabel: a title for the outputs, or nil
"
Class {
	#name : 'DMNDecisionTable',
	#superclass : 'DMNExpression',
	#instVars : [
		'inputs',
		'outputs',
		'rules',
		'hitPolicy',
		'annotations',
		'outputLabel'
	],
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNDecisionTable class >> kind [

	^ 'decision table'
]

{ #category : 'accessing' }
DMNDecisionTable >> addInput: aDMNInputColumn [

	^ inputs add: (self own: aDMNInputColumn)
]

{ #category : 'accessing' }
DMNDecisionTable >> addOutput: aDMNOutputColumn [

	^ outputs add: (self own: aDMNOutputColumn)
]

{ #category : 'accessing' }
DMNDecisionTable >> addRule: aDMNRule [

	aDMNRule number: rules size + 1.
	self own: aDMNRule.
	aDMNRule conditions size = inputs size ifFalse: [
			aDMNRule refuse: 'It has {1} conditions for {2} inputs' format: {
					aDMNRule conditions size.
					inputs size } ].
	aDMNRule results size = outputs size ifFalse: [
			aDMNRule refuse: 'It has {1} results for {2} outputs' format: {
					aDMNRule results size.
					outputs size } ].
	^ rules add: aDMNRule
]

{ #category : 'analysis' }
DMNDecisionTable >> analysis [
	"Look for cases that no rule covers, and for rules that overlap where they must not."

	^ DMNAnalysis of: self
]

{ #category : 'accessing' }
DMNDecisionTable >> annotations [
	"The titles of the columns for remarks."

	^ annotations
]

{ #category : 'enumerating' }
DMNDecisionTable >> children [

	^ inputs , outputs , rules
]

{ #category : 'running' }
DMNDecisionTable >> compileFor: aDictionary [
	"Read my cells for the names in the dictionary. An error in a cell is an error of the person who writes the table, so it is signalled."

	| problems |
	problems := self compileKeys: aDictionary keys.
	problems ifNotEmpty: [ DMNError signal: problems first text in: problems first place ]
]

{ #category : 'private' }
DMNDecisionTable >> compileKeys: someNames [
	"Read my cells without a model, for these names and those of my inputs. Answer the problems."

	| problems types |
	problems := OrderedCollection new.
	types := Dictionary new.
	inputs do: [ :each | each plainName ifNotNil: [ :found | types at: found put: FEELType any ] ].
	someNames do: [ :each | types at: each put: FEELType any ].
	self compileWith: (DMNCompiler model: self model problems: problems) names: (FEELNames types: types).
	^ problems
]

{ #category : 'compiling' }
DMNDecisionTable >> compilePartsWith: aDMNCompiler names: aFEELNames [

	self validate.
	super compilePartsWith: aDMNCompiler names: aFEELNames
]

{ #category : 'evaluating' }
DMNDecisionTable >> defaultIn: aFEELScope [
	"The value when no rule matches: null, unless an output has a default."

	| context |
	(outputs anySatisfy: [ :each | each default isNotNil ]) ifFalse: [
			aFEELScope run addProblem: (FEELProblem text: 'No rule matches').
			^ nil ].
	outputs size = 1 ifTrue: [ ^ outputs first defaultIn: aFEELScope ].
	context := OrderedDictionary new.
	outputs do: [ :each | context at: each name put: (each defaultIn: aFEELScope) ].
	^ context
]

{ #category : 'evaluating' }
DMNDecisionTable >> evaluateIn: aFEELScope [

	| result |
	result := DMNTableResult of: self.
	aFEELScope run addTable: result.
	^ result evaluateIn: aFEELScope
]

{ #category : 'analysis' }
DMNDecisionTable >> faults [
	"The DMNFault that are sure. The doubts of my analysis tell what cannot be decided."

	^ self analysis faults
]

{ #category : 'analysis' }
DMNDecisionTable >> hasDefault [
	"Say whether I have a value when no rule matches."

	^ outputs anySatisfy: [ :each | each default isNotNil ]
]

{ #category : 'accessing' }
DMNDecisionTable >> hitPolicy [

	^ hitPolicy
]

{ #category : 'accessing' }
DMNDecisionTable >> hitPolicy: anObject [
	"Take a DMNHitPolicy or its name, such as 'FIRST', 'COLLECT' or 'C+'."

	hitPolicy := anObject asDMNHitPolicy ifNil: [ self refuse: 'There is no hit policy ' , anObject ]
]

{ #category : 'initialization' }
DMNDecisionTable >> initialize [

	super initialize.
	inputs := OrderedCollection new.
	outputs := OrderedCollection new.
	rules := OrderedCollection new.
	annotations := OrderedCollection new.
	hitPolicy := DMNUniquePolicy new
]

{ #category : 'building' }
DMNDecisionTable >> input: aString [
	"Add an input. The text is a name or another expression of FEEL."

	^ self input: aString type: nil
]

{ #category : 'building' }
DMNDecisionTable >> input: aString type: aTypeName [

	^ self addInput: (DMNInputColumn new
			   expression: aString asDMNExpression;
			   typeName: aTypeName;
			   yourself)
]

{ #category : 'accessing' }
DMNDecisionTable >> inputs [

	^ inputs
]

{ #category : 'testing' }
DMNDecisionTable >> isDecisionTable [

	^ true
]

{ #category : 'building' }
DMNDecisionTable >> output: aString [

	^ self output: aString type: nil
]

{ #category : 'building' }
DMNDecisionTable >> output: aString type: aTypeName [

	^ self addOutput: (DMNOutputColumn new
			   name: aString;
			   typeName: aTypeName;
			   yourself)
]

{ #category : 'accessing' }
DMNDecisionTable >> outputLabel: aString [

	outputLabel := aString
]

{ #category : 'accessing' }
DMNDecisionTable >> outputTitle [
	"What stands above a single output that has no name."

	outputLabel ifNotNil: [ ^ outputLabel ].
	^ self node ifNil: [ '' ] ifNotNil: [ :node | node name ]
]

{ #category : 'accessing' }
DMNDecisionTable >> outputs [

	^ outputs
]

{ #category : 'analysis' }
DMNDecisionTable >> prepareAnalysis [
	"Read my cells. One that FEEL cannot read is left broken."

	self node ifNil: [ ^ self compileKeys: #(  ) ].
	self model compile
]

{ #category : 'building' }
DMNDecisionTable >> rule: someConditions gives: someResults [
	"Add a rule. The conditions and the results are texts of FEEL, one for each input and one for each output."

	^ self addRule: (DMNRule new
			   conditions: someConditions results: someResults;
			   yourself)
]

{ #category : 'accessing' }
DMNDecisionTable >> rules [

	^ rules
]

{ #category : 'evaluating' }
DMNDecisionTable >> runWith: aDictionary [
	"Run me without a model. The dictionary, or a collection of associations, goes from names to values. Answer a DMNTableResult."

	| run values |
	run := DMNRun new.
	values := run feelValueOf: (aDictionary as: Dictionary).
	self compileFor: values.
	run activeDo: [ self valueIn: (FEELScope run: run bindings: values) ].
	^ run tables first
]

{ #category : 'private' }
DMNDecisionTable >> typeOfParts [

	| element |
	element := outputs size = 1
		           ifTrue: [ outputs first type ]
		           ifFalse: [ FEELType contextOf: (outputs collect: [ :each | each name -> each type ]) ].
	^ hitPolicy typeOf: element
]

{ #category : 'reading' }
DMNDecisionTable >> validate [
	"Refuse a table that the standard does not allow."

	| names |
	outputs ifEmpty: [ self refuse: 'There is no output' ].
	outputs size = 1 ifTrue: [ ^ self ].
	names := Set new.
	outputs do: [ :each |
			each name ifNil: [ self refuse: 'With more than one output, each output needs a name' ].
			(names includes: each name) ifTrue: [ self refuse: 'There are two outputs ' , each name ].
			names add: each name ]
]

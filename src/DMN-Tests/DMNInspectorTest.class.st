"
I test the panes that show a model, a run and a table in the inspector. I build each pane, and I look at the graph.
"
Class {
	#name : 'DMNInspectorTest',
	#superclass : 'FEELTestCase',
	#instVars : [
		'run'
	],
	#category : 'DMN-Tests-Model',
	#package : 'DMN-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
DMNInspectorTest >> build: aSelector of: anObject [
	"Answer the pane that the inspector shows."

	| presenter |
	presenter := anObject perform: aSelector with: (SpPresenterBuilder newApplication: SpApplication new).
	presenter build.
	^ presenter
]

{ #category : 'running' }
DMNInspectorTest >> setUp [

	super setUp.
	run := DMNModelTest new shop runWith: { ('Age of the guest' -> 12) }.
	run valueOf: 'Price'
]

{ #category : 'helpers' }
DMNInspectorTest >> shapeOf: aName in: aDMNGraph [

	^ aDMNGraph shapes at: (run model nodeNamed: aName)
]

{ #category : 'tests' }
DMNInspectorTest >> testEveryPaneBuilds [

	{
		run.
		run model.
		run tables first.
		run tables first table.
		(run resultOf: 'Price') } do: [ :each |
			| panes |
			panes := each class methods select: [ :method |
				         method protocolName = '*DMN-Inspector' and: [ method hasPragmaNamed: #inspectorPresentationOrder:title: ] ].
			self denyEmpty: panes.
			panes do: [ :method | self build: method selector of: each ] ]
]

{ #category : 'tests' }
DMNInspectorTest >> testGraphOfARun [

	| graph |
	graph := DMNGraph ofRun: run.
	self assert: graph canvas nodes size equals: 3.
	self assert: graph canvas lines size equals: 2.
	self assert: (self shapeOf: 'Price' in: graph) model value equals: 5.
	self assert: (self shapeOf: 'Price' in: graph) position y < (self shapeOf: 'Ticket' in: graph) position y.
	self assert: (self shapeOf: 'Ticket' in: graph) position y < (self shapeOf: 'Age of the guest' in: graph) position y
]

{ #category : 'tests' }
DMNInspectorTest >> testGraphOfEveryModelOfTheKit [
	"Any model has a graph."

	#( '0004-lending' '0085-decision-services' '0086-import' '0030-user-defined-functions' ) do: [ :name |
			| model |
			model := DMNModel fromFile: DMNRepository directory / 'tck' / 'compliance-level-3' / name / (name , '.dmn').
			self assert: (DMNGraph of: model) canvas nodes size >= model nodes size ]
]

{ #category : 'tests' }
DMNInspectorTest >> testRowsOfATable [

	| pane |
	pane := self build: #inspectionRules: of: run tables first.
	self assert: (pane columns collect: [ :each | each title ] as: Array) equals: #( 'U' 'Match' 'Ticket = "reduced"'
	   'Price' ).
	self
		assert: (pane columns collect: [ :each | each evaluation value: run tables first rules first ] as: Array)
		equals: #( '1' 'taken' '"reduced" -> yes' '5' )
]

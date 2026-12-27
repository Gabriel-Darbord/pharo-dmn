Extension { #name : 'DMNDecisionTable' }

{ #category : '*DMN-Inspector' }
DMNDecisionTable >> inspectionFaults: aBuilder [
	"Cases that no rule covers, rules that overlap where they must not, and what nobody can decide before a run."

	<inspectorPresentationOrder: 1 title: 'Faults'>
	| analysis |
	analysis := self analysis.
	^ aBuilder newTable
		  beResizable;
		  addColumn: ((SpStringTableColumn title: 'Sure' evaluated: [ :each |
						    (analysis faults includes: each)
							    ifTrue: [ 'yes' ]
							    ifFalse: [ 'no' ] ])
				   width: 50;
				   yourself);
		  addColumn: (SpStringTableColumn title: 'Fault' evaluated: [ :each | each text ]);
		  items: analysis faults , analysis doubts;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNDecisionTable >> inspectionRules: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Rules'>
	| presenter |
	presenter := aBuilder newTable.
	presenter
		beResizable;
		addColumn: (SpStringTableColumn title: hitPolicy letter evaluated: [ :each | each number asString ]).
	inputs doWithIndex: [ :input :index |
		presenter addColumn: (SpStringTableColumn title: input heading evaluated: [ :each | (each conditions at: index) trimBoth ]) ].
	outputs doWithIndex: [ :output :index |
		presenter addColumn: (SpStringTableColumn title: output heading evaluated: [ :each | (each results at: index) text trimBoth ]) ].
	^ presenter
		  items: rules;
		  yourself
]

Extension { #name : 'DMNDecisionTable' }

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

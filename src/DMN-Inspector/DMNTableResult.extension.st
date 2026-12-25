Extension { #name : 'DMNTableResult' }

{ #category : '*DMN-Inspector' }
DMNTableResult >> columnTitled: aString evaluated: aBlock [

	^ (SpStringTableColumn title: aString evaluated: aBlock)
		  displayBackgroundColor: [ :each | each rowColor ];
		  displayBold: [ :each | each isMatch ];
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNTableResult >> inspectionExplanation: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Why'>
	^ aBuilder newText
		  text: self explanation;
		  beNotEditable;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNTableResult >> inspectionRules: aBuilder [
	"The rows of the rules that match are marked, and every cell says yes or no to its input."

	<inspectorPresentationOrder: 0 title: 'Rules'>
	| presenter |
	presenter := aBuilder newTable.
	presenter
		beResizable;
		addColumn: (self columnTitled: table hitPolicy letter evaluated: [ :each | each number asString ]);
		addColumn: (self columnTitled: 'Match' evaluated: [ :each | each matchText ]).
	table inputs doWithIndex: [ :input :index |
			presenter addColumn: ((SpStringTableColumn
					  title: ('{1} = {2}' format: {
									   input heading.
									   (FEELType shortTextOf: (inputs at: index)) })
					  evaluated: [ :each | each cellTexts at: index ])
					 displayBackgroundColor: [ :each | each colorOf: (each cells at: index) ];
					 yourself) ].
	table outputs doWithIndex: [ :output :index |
		presenter addColumn: (self columnTitled: output heading evaluated: [ :each | each resultTextAt: index ]) ].
	^ presenter
		  items: rules;
		  yourself
]

;; RecipeVault
;; A decentralized culinary innovation platform with taste-test milestone releases

;; Constants
(define-constant HEAD_CHEF tx-sender)
(define-constant MINIMUM_FOODIE_CONTRIBUTION u200)
(define-constant TASTING_PERIOD u672) ;; ~7 days in blocks
(define-constant FOODIE_CONSENSUS u550) ;; 55.0% represented as 550/1000
(define-constant MAX_RECIPE_BUDGET u600000000)
(define-constant MIN_DISH_NAME_LENGTH u8)
(define-constant MIN_DESCRIPTION_LENGTH u20)

;; Error codes
(define-constant ERR_HEAD_CHEF_ONLY (err u400))
(define-constant ERR_INVALID_RECIPE (err u401))
(define-constant ERR_DUPLICATE_BACKING (err u402))
(define-constant ERR_INSUFFICIENT_CONTRIBUTION (err u403))
(define-constant ERR_TASTING_CLOSED (err u404))
(define-constant ERR_COURSE_INVALID (err u405))
(define-constant ERR_RECIPE_NOT_APPROVED (err u406))
(define-constant ERR_INVALID_BUDGET (err u407))
(define-constant ERR_INVALID_COURSE_COUNT (err u408))
(define-constant ERR_INVALID_DISH_NAME (err u409))
(define-constant ERR_INVALID_DESCRIPTION (err u410))

;; Data Maps and Variables
(define-map CulinaryRecipes
    { recipe-id: uint }
    {
        chef: principal,
        dish-name: (string-ascii 100),
        culinary-vision: (string-ascii 500),
        total-budget: uint,
        course-count: uint,
        current-course: uint,
        proposal-block: uint,
        tasting-deadline: uint,
        status: (string-ascii 20),
        total-approval: uint,
        total-rejection: uint,
        total-foodie-weight: uint
    }
)

(define-map RecipeCourses
    { recipe-id: uint, course-id: uint }
    {
        ingredient-budget: uint,
        course-description: (string-ascii 200),
        status: (string-ascii 20),
        taste-notes: (optional (string-ascii 200))
    }
)

(define-map FoodieBacking
    { recipe-id: uint, foodie: principal }
    {
        contribution-amount: uint,
        approves-recipe: bool,
        invested-amount: uint
    }
)

(define-map FoodiePortfolio
    { foodie: principal }
    { total-invested: uint }
)

(define-data-var recipe-counter uint u0)

;; Helper function to get current block height
(define-private (get-current-block-height)
    burn-block-height
)

;; Private functions
(define-private (is-head-chef)
    (is-eq tx-sender HEAD_CHEF)
)

(define-private (calculate-foodie-weight (contribution-amount uint))
    contribution-amount
)

(define-private (is-valid-recipe-id (recipe-id uint))
    (and (> recipe-id u0) (<= recipe-id (var-get recipe-counter)))
)

(define-private (is-valid-course-id (course-id uint) (course-count uint))
    (< course-id course-count)
)

(define-private (is-valid-budget (amount uint))
    (and (> amount u0) (<= amount MAX_RECIPE_BUDGET))
)

(define-private (is-valid-dish-name (name (string-ascii 100)))
    (>= (len name) MIN_DISH_NAME_LENGTH)
)

(define-private (is-valid-description (desc (string-ascii 500)))
    (>= (len desc) MIN_DESCRIPTION_LENGTH)
)

(define-private (validate-and-process-backing (approval-choice bool) (foodie-weight uint) (recipe-data (tuple (total-approval uint) (total-rejection uint) (total-foodie-weight uint))))
    (let (
        (safe-approval (validate-approval-choice approval-choice))
        (current-approval (get total-approval recipe-data))
        (current-rejection (get total-rejection recipe-data))
        (current-total-weight (get total-foodie-weight recipe-data))
    )
        {
            total-approval: (if safe-approval 
                (+ current-approval foodie-weight)
                current-approval
            ),
            total-rejection: (if safe-approval
                current-rejection
                (+ current-rejection foodie-weight)
            ),
            total-foodie-weight: (+ current-total-weight foodie-weight)
        }
    )
)

(define-private (validate-approval-choice (approval-choice bool))
    (if approval-choice true false)
)

(define-private (safe-merge-recipe-backing (recipe-map {
        chef: principal,
        dish-name: (string-ascii 100),
        culinary-vision: (string-ascii 500),
        total-budget: uint,
        course-count: uint,
        current-course: uint,
        proposal-block: uint,
        tasting-deadline: uint,
        status: (string-ascii 20),
        total-approval: uint,
        total-rejection: uint,
        total-foodie-weight: uint
    }) 
    (backing-updates {
        total-approval: uint,
        total-rejection: uint,
        total-foodie-weight: uint
    }))
    (merge recipe-map
        {
            total-approval: (get total-approval backing-updates),
            total-rejection: (get total-rejection backing-updates),
            total-foodie-weight: (get total-foodie-weight backing-updates)
        }
    )
)

;; Public functions
(define-public (propose-culinary-recipe (dish-name (string-ascii 100)) 
                                        (culinary-vision (string-ascii 500)) 
                                        (total-budget uint)
                                        (course-count uint))
    (begin
        (asserts! (is-valid-dish-name dish-name) ERR_INVALID_DISH_NAME)
        (asserts! (is-valid-description culinary-vision) ERR_INVALID_DESCRIPTION)
        (asserts! (is-valid-budget total-budget) ERR_INVALID_BUDGET)
        (asserts! (and (> course-count u0) (<= course-count u5)) ERR_INVALID_COURSE_COUNT)
        
        (let ((recipe-id (+ (var-get recipe-counter) u1))
              (current-height (get-current-block-height)))
            (map-set CulinaryRecipes
                { recipe-id: recipe-id }
                {
                    chef: tx-sender,
                    dish-name: dish-name,
                    culinary-vision: culinary-vision,
                    total-budget: total-budget,
                    course-count: course-count,
                    current-course: u0,
                    proposal-block: current-height,
                    tasting-deadline: (+ current-height TASTING_PERIOD),
                    status: "TASTING",
                    total-approval: u0,
                    total-rejection: u0,
                    total-foodie-weight: u0
                }
            )
            (var-set recipe-counter recipe-id)
            (ok recipe-id)
        )
    )
)

(define-public (design-recipe-course (recipe-id uint) 
                                   (course-id uint)
                                   (ingredient-budget uint)
                                   (course-description (string-ascii 200)))
    (begin
        (asserts! (>= (len course-description) MIN_DESCRIPTION_LENGTH) ERR_INVALID_DESCRIPTION)
        (let ((recipe (unwrap! (map-get? CulinaryRecipes {recipe-id: recipe-id}) ERR_INVALID_RECIPE)))
            (asserts! (is-valid-recipe-id recipe-id) ERR_INVALID_RECIPE)
            (asserts! (is-valid-budget ingredient-budget) ERR_INVALID_BUDGET)
            (asserts! (is-valid-course-id course-id (get course-count recipe)) ERR_COURSE_INVALID)
            (asserts! (is-eq (get chef recipe) tx-sender) ERR_HEAD_CHEF_ONLY)
            
            (map-set RecipeCourses
                { recipe-id: recipe-id, course-id: course-id }
                {
                    ingredient-budget: ingredient-budget,
                    course-description: course-description,
                    status: "PREPARING",
                    taste-notes: none
                }
            )
            (ok true)
        )
    )
)

(define-public (provide-foodie-backing (recipe-id uint) (approve-recipe bool) (contribution-amount uint))
    (let (
        (recipe (unwrap! (map-get? CulinaryRecipes {recipe-id: recipe-id}) ERR_INVALID_RECIPE))
        (current-block (get-current-block-height))
        (foodie-weight (calculate-foodie-weight contribution-amount))
        (safe-approval (validate-approval-choice approve-recipe))
    )
        (asserts! (is-valid-recipe-id recipe-id) ERR_INVALID_RECIPE)
        (asserts! (>= contribution-amount MINIMUM_FOODIE_CONTRIBUTION) ERR_INSUFFICIENT_CONTRIBUTION)
        (asserts! (<= current-block (get tasting-deadline recipe)) ERR_TASTING_CLOSED)
        (asserts! (is-none (map-get? FoodieBacking {recipe-id: recipe-id, foodie: tx-sender})) ERR_DUPLICATE_BACKING)
        
        (try! (stx-transfer? contribution-amount tx-sender (as-contract tx-sender)))
        
        (map-set FoodieBacking
            {recipe-id: recipe-id, foodie: tx-sender}
            {
                contribution-amount: contribution-amount,
                approves-recipe: safe-approval,
                invested-amount: contribution-amount
            }
        )
        
        (let (
            (updated-backing (validate-and-process-backing 
                safe-approval
                foodie-weight
                {
                    total-approval: (get total-approval recipe),
                    total-rejection: (get total-rejection recipe),
                    total-foodie-weight: (get total-foodie-weight recipe)
                }
            ))
        )
            (map-set CulinaryRecipes
                {recipe-id: recipe-id}
                (safe-merge-recipe-backing recipe updated-backing)
            )
            (ok true)
        )
    )
)

(define-public (submit-taste-notes 
    (recipe-id uint)
    (course-id uint)
    (notes (string-ascii 200)))
    
    (let (
        (recipe (unwrap! (map-get? CulinaryRecipes {recipe-id: recipe-id}) ERR_INVALID_RECIPE))
        (course (unwrap! (map-get? RecipeCourses {recipe-id: recipe-id, course-id: course-id}) ERR_COURSE_INVALID))
    )
        (asserts! (is-valid-recipe-id recipe-id) ERR_INVALID_RECIPE)
        (asserts! (is-valid-course-id course-id (get course-count recipe)) ERR_COURSE_INVALID)
        (asserts! (is-eq (get chef recipe) tx-sender) ERR_HEAD_CHEF_ONLY)
        (asserts! (is-eq course-id (get current-course recipe)) ERR_COURSE_INVALID)
        
        (map-set RecipeCourses
            {recipe-id: recipe-id, course-id: course-id}
            (merge course
                {
                    status: "REVIEW_PENDING",
                    taste-notes: (some notes)
                }
            )
        )
        (ok true)
    )
)

(define-public (approve-course-completion (recipe-id uint) (course-id uint))
    (let (
        (recipe (unwrap! (map-get? CulinaryRecipes {recipe-id: recipe-id}) ERR_INVALID_RECIPE))
        (course (unwrap! (map-get? RecipeCourses {recipe-id: recipe-id, course-id: course-id}) ERR_COURSE_INVALID))
    )
        (asserts! (is-valid-recipe-id recipe-id) ERR_INVALID_RECIPE)
        (asserts! (is-valid-course-id course-id (get course-count recipe)) ERR_COURSE_INVALID)
        (asserts! (is-head-chef) ERR_HEAD_CHEF_ONLY)
        
        (try! (as-contract (stx-transfer? (get ingredient-budget course) tx-sender (get chef recipe))))
        
        (map-set RecipeCourses
            {recipe-id: recipe-id, course-id: course-id}
            (merge course {status: "SERVED"})
        )
        
        (map-set CulinaryRecipes
            {recipe-id: recipe-id}
            (merge recipe
                {
                    current-course: (+ course-id u1),
                    status: (if (>= (+ course-id u1) (get course-count recipe))
                        "COMPLETED"
                        "TASTING"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-culinary-recipe (recipe-id uint))
    (map-get? CulinaryRecipes {recipe-id: recipe-id})
)

(define-read-only (get-recipe-course (recipe-id uint) (course-id uint))
    (map-get? RecipeCourses {recipe-id: recipe-id, course-id: course-id})
)

(define-read-only (get-foodie-backing (recipe-id uint) (foodie principal))
    (map-get? FoodieBacking {recipe-id: recipe-id, foodie: foodie})
)

(define-read-only (get-recipe-verdict (recipe-id uint))
    (let ((recipe (unwrap! (map-get? CulinaryRecipes {recipe-id: recipe-id}) ERR_INVALID_RECIPE))
          (current-block (get-current-block-height)))
        (asserts! (is-valid-recipe-id recipe-id) ERR_INVALID_RECIPE)
        (if (>= current-block (get tasting-deadline recipe))
            (let (
                (total-weight (get total-foodie-weight recipe))
                (approval-support (get total-approval recipe))
            )
                (if (and
                    (> total-weight u0)
                    (>= (* approval-support u1000) (* total-weight FOODIE_CONSENSUS))
                )
                    (ok "APPROVED")
                    (ok "DECLINED")
                )
            )
            (ok "TASTING_ACTIVE")
        )
    )
)

(define-read-only (get-recipe-counter)
    (var-get recipe-counter)
)

(define-read-only (get-foodie-portfolio (foodie principal))
    (default-to { total-invested: u0 } (map-get? FoodiePortfolio { foodie: foodie }))
)
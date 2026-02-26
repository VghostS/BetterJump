using UnityEngine;

public class move : MonoBehaviour
{
    public Rigidbody2D rb;
    public float speed = 5f;
    public float jumpForce = 10f;
    public float GroundDistance = 1.2f;
    float inputX;
    bool facingRight = true;
    bool isGrounded = true;

    public Animator anim;
    public GameObject sprite;
    public AudioSource jumpSound;

    [Header("Better Gravity")]
    public float fallMultiplier = 2.5f;
    public float lowJumpMultiplier = 2f;

    [Header("Coyote Time")]
    public float coyoteTime = 0.1f;
    private float coyoteTimeCounter;

    [Header("Jump Buffer")]
    public float jumpBufferTime = 0.1f;
    private float jumpBufferCounter;

    void Update()
    {
        inputX = Input.GetAxis("Horizontal");
        rb.linearVelocity = new Vector2(inputX * speed, rb.linearVelocity.y);

        // Ground Check
        isGrounded = Physics2D.Raycast(transform.position, Vector2.down, GroundDistance, LayerMask.GetMask("Ground"));

        // Coyote Time
        if (isGrounded)
            coyoteTimeCounter = coyoteTime;
        else
            coyoteTimeCounter -= Time.deltaTime;

        // Jump Buffer Input
        if (Input.GetButtonDown("Jump"))
            jumpBufferCounter = jumpBufferTime;
        else
            jumpBufferCounter -= Time.deltaTime;

        // Jump Execution (Coyote + Buffer Combined)
        if (coyoteTimeCounter > 0f && jumpBufferCounter > 0f)
        {
            jumpSound.Play();
            rb.linearVelocity = new Vector2(rb.linearVelocity.x, jumpForce);

            coyoteTimeCounter = 0f;
            jumpBufferCounter = 0f;
        }

        // Flip
        if (!facingRight && inputX > 0)
            flip();
        else if (facingRight && inputX < 0)
            flip();

        anim.SetBool("isRunning", inputX != 0);

        // Variable Jump Height
        if (Input.GetButtonUp("Jump") && rb.linearVelocity.y > 0)
        {
            rb.linearVelocity = new Vector2(rb.linearVelocity.x, rb.linearVelocity.y * 0.5f);
        }

        // Better Gravity
        if (rb.linearVelocity.y < 0)
        {
            rb.linearVelocity += Vector2.up * Physics2D.gravity.y * (fallMultiplier - 1) * Time.deltaTime;
        }
        else if (rb.linearVelocity.y > 0 && !Input.GetButton("Jump"))
        {
            rb.linearVelocity += Vector2.up * Physics2D.gravity.y * (lowJumpMultiplier - 1) * Time.deltaTime;
        }
    }

    void flip()
    {
        facingRight = !facingRight;
        Vector3 scale = transform.localScale;
        scale.x *= -1;
        transform.localScale = scale;
    }

    [Space(12)]
    public GameObject DEDVFX;

    public void DED()
    {
        speed = 0f;
        jumpForce = 0f;
        rb.gravityScale = 0f;
        rb.linearVelocity = Vector2.zero;
        sprite.SetActive(false);
        DEDVFX.SetActive(true);
    }
}
